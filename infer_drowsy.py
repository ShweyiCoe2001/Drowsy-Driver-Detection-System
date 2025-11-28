# infer_drowsy.py
# Run: python3 infer_drowsy.py --input path_or_camera --output status.json
import argparse, json, time, sys
import cv2
import mediapipe as mp
import numpy as np

def landmarks_to_eye_ratio(landmarks, eye_indices):
    # landmarks: list of (x,y)
    pts = np.array([landmarks[i] for i in eye_indices])
    # compute vertical distances / horizontal distances as simple EAR-like
    A = np.linalg.norm(pts[1] - pts[5])
    B = np.linalg.norm(pts[2] - pts[4])
    C = np.linalg.norm(pts[0] - pts[3])
    ear = (A + B) / (2.0 * C + 1e-6)
    return ear

def estimate_head_pose(image_points, img_size):
    # image_points: 2D points for solvePnP. We use nose tip, eyes, mouth corners etc
    # 3D model coords (approx) for those points:
    model_points = np.array([
        (0.0, 0.0, 0.0),    # nose tip
        (0.0, -63.6, -12.5),# chin (approx)
        (-43.3, 32.7, -26.0),# left eye left corner
        (43.3, 32.7, -26.0), # right eye right corner
        (-28.9, -28.9, -24.1), # left mouth corner
        (28.9, -28.9, -24.1)  # right mouth corner
    ], dtype=np.float64)

    # camera internals
    focal_length = img_size[1]
    center = (img_size[1]/2, img_size[0]/2)
    camera_matrix = np.array([
        [focal_length, 0, center[0]],
        [0, focal_length, center[1]],
        [0, 0, 1]
    ], dtype = "double")

    dist_coeffs = np.zeros((4,1)) # assume no lens distortion

    success, rotation_vector, translation_vector = cv2.solvePnP(
        model_points, image_points, camera_matrix, dist_coeffs, flags=cv2.SOLVEPNP_ITERATIVE)
    if not success:
        return None
    rmat, _ = cv2.Rodrigues(rotation_vector)
    # compute Euler angles
    sy = np.sqrt(rmat[0,0]*rmat[0,0] + rmat[1,0]*rmat[1,0])
    singular = sy < 1e-6
    if not singular:
        x = np.arctan2(rmat[2,1], rmat[2,2])
        y = np.arctan2(-rmat[2,0], sy)
        z = np.arctan2(rmat[1,0], rmat[0,0])
    else:
        x = np.arctan2(-rmat[1,2], rmat[1,1])
        y = np.arctan2(-rmat[2,0], sy)
        z = 0
    # convert to degrees
    return np.degrees([x, y, z])

def main(args):
    mp_face = mp.solutions.face_mesh
    # indices for left/right eye in MediaPipe face mesh (some common ones)
    left_eye_idx = [33, 160, 158, 133, 153, 144]  # approximate
    right_eye_idx = [362, 385, 387, 263, 373, 380]

    cap = None
    if args.input is None or args.input.lower() in ['webcam','camera','0']:
        cap = cv2.VideoCapture(0)
    else:
        cap = cv2.VideoCapture(args.input)

    with mp_face.FaceMesh(static_image_mode=False,
                          max_num_faces=1,
                          refine_landmarks=True,
                          min_detection_confidence=0.5) as face_mesh:

        closed_frames = 0
        total_frames = 0
        state = "UNKNOWN"
        reason = ""
        score = 0.0
        start = time.time()
        frame_limit = args.max_frames

        while cap.isOpened():
            ret, frame = cap.read()
            if not ret:
                break
            total_frames += 1
            img_rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            results = face_mesh.process(img_rgb)
            h,w,_ = frame.shape

            if results.multi_face_landmarks:
                lm = results.multi_face_landmarks[0].landmark
                # convert to pixel coords
                landmarks = [(int(p.x*w), int(p.y*h)) for p in lm]

                # compute EAR for both eyes
                left_ear = landmarks_to_eye_ratio(landmarks, left_eye_idx)
                right_ear = landmarks_to_eye_ratio(landmarks, right_eye_idx)
                ear = (left_ear + right_ear)/2.0

                # basic thresholds (tune these)
                EAR_THRESHOLD = 0.20
                CONSEC_FRAMES = 8  # ~0.25s at 30fps

                if ear < EAR_THRESHOLD:
                    closed_frames += 1
                else:
                    closed_frames = 0

                # compute head pose using 6 points:
                try:
                    # pick approximate points: nose tip (1), chin (152), left eye corner (33), right eye corner (263), left mouth (61), right mouth (291)
                    image_points = np.array([
                        landmarks[1],    # nose tip
                        landmarks[152],  # chin
                        landmarks[33],   # left eye corner
                        landmarks[263],  # right eye corner
                        landmarks[61],   # left mouth
                        landmarks[291]   # right mouth
                    ], dtype=np.float64)
                    angles = estimate_head_pose(image_points, frame.shape)
                except Exception as e:
                    angles = None

                looking_away = False
                if angles is not None:
                    yaw = angles[1]  # yaw (left/right)
                    # if yaw is large, user not looking forward
                    if abs(yaw) > args.yaw_thresh:
                        looking_away = True

                # Decide state
                if closed_frames >= CONSEC_FRAMES:
                    state = "DROWSY"
                    reason = f"eyes closed ({closed_frames} frames, EAR={ear:.3f})"
                    score = 1.0
                elif looking_away:
                    state = "LOOKING_AWAY"
                    reason = f"yaw={yaw:.1f} deg"
                    score = 0.7
                else:
                    state = "ALERT"
                    reason = f"EAR={ear:.3f}"
                    score = 0.0

            else:
                state = "NO_FACE"
                reason = "no face detected"
                score = 0.0

            # If we are running on a file (not webcam) break after processing reasonable frames
            if args.input and args.input.lower() not in ['webcam','camera','0']:
                # for video: break after some frames or end. for image, break after 1 frame
                if frame_limit and total_frames >= frame_limit:
                    break

            # If running interactive (webcam) optionally display and allow quick exit
            if args.display:
                cv2.putText(frame, f"State: {state}", (10,30), cv2.FONT_HERSHEY_SIMPLEX, 1, (0,255,0), 2)
                cv2.imshow('Drowsy Inference', frame)
                if cv2.waitKey(1) & 0xFF == ord('q'):
                    break

            # For quick file mode, we stop once we have meaningful state
            if args.input and args.input.lower() not in ['webcam','camera','0'] and total_frames>=5:
                break

        # write status output
        out = {'state': state, 'score': float(score), 'reason': reason}
        with open(args.output, 'w') as f:
            json.dump(out, f)

    cap.release()
    if args.display:
        cv2.destroyAllWindows()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--input', default=None, help='path to image or video, or "webcam"')
    parser.add_argument('--output', default='status.json', help='status output json file')
    parser.add_argument('--display', action='store_true', help='show video')
    parser.add_argument('--max_frames', type=int, default=30, help='max frames to process (for video mode)')
    parser.add_argument('--yaw_thresh', type=float, default=20.0, help='yaw threshold degrees to detect looking away')
    args = parser.parse_args()
    main(args)

