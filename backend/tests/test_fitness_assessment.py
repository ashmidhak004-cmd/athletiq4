import sys
import unittest
from pathlib import Path

BACKEND_DIR = str(Path(__file__).resolve().parents[1])
if BACKEND_DIR not in sys.path:
    sys.path.insert(0, BACKEND_DIR)

from app.services.fitness_algorithms import (  # noqa: E402
    build_feedback,
    calculate_angle_2d,
    calculate_epley_1rm,
    calculate_ruler_drop_reaction_time,
    calculate_sit_and_reach,
    calculate_vertical_jump_height,
    calculate_y_balance_score,
    evaluate_posture_for_test,
)
from app.services.fitness_knowledge import get_catalog  # noqa: E402


class TestFitnessCatalogAndAlgorithms(unittest.TestCase):
    def test_catalog_has_six_assessments_and_six_exercises(self):
        catalog = get_catalog()
        ids = [a["id"] for a in catalog["assessments"]]
        self.assertEqual(
            ids,
            [
                "vertical_jump",
                "one_rm",
                "sit_and_reach",
                "ruler_drop",
                "y_balance",
                "wall_toss",
            ],
        )
        ex_ids = [e["id"] for e in catalog["strength_exercises"]]
        self.assertEqual(
            ex_ids,
            [
                "bench_press",
                "biceps_curl",
                "triceps_pushdown",
                "squat",
                "calf_raise",
                "deadlift",
            ],
        )

    def test_angle_2d_right_and_straight_angles(self):
        self.assertAlmostEqual(
            calculate_angle_2d((0, 1), (0, 0), (1, 0)),
            90.0,
            places=1,
        )
        self.assertAlmostEqual(
            calculate_angle_2d((-1, 0), (0, 0), (1, 0)),
            180.0,
            places=1,
        )

    def test_epley_1rm_formula(self):
        direct = calculate_epley_1rm(100.0, 1)
        self.assertEqual(direct["estimated_1rm_kg"], 100.0)
        self.assertFalse(direct["is_submaximal"])

        submax = calculate_epley_1rm(60.0, 5)
        self.assertAlmostEqual(submax["estimated_1rm_kg"], 70.0, places=2)
        self.assertTrue(submax["is_submaximal"])

        high_reps = calculate_epley_1rm(40.0, 12)
        self.assertIn("10 repetitions or fewer", high_reps["accuracy_note"])

        with self.assertRaises(ValueError):
            calculate_epley_1rm(0, 5)
        with self.assertRaises(ValueError):
            calculate_epley_1rm(50, 31)

    def test_vertical_jump_requires_calibration_for_cm(self):
        uncal = calculate_vertical_jump_height(500.0, 400.0, px_per_cm=None)
        self.assertFalse(uncal["calibrated"])
        self.assertIsNone(uncal["jump_height_cm"])
        self.assertEqual(uncal["unit"], "px")

        cal = calculate_vertical_jump_height(500.0, 400.0, px_per_cm=2.0)
        self.assertTrue(cal["calibrated"])
        self.assertEqual(cal["jump_height_cm"], 50.0)
        self.assertEqual(cal["unit"], "cm")

    def test_sit_and_reach_with_38cm_heel_reference(self):
        uncal = calculate_sit_and_reach(200.0, 220.0, px_per_cm=None)
        self.assertFalse(uncal["calibrated"])
        self.assertIsNone(uncal["reach_cm"])

        cal = calculate_sit_and_reach(200.0, 220.0, px_per_cm=4.0)
        self.assertTrue(cal["calibrated"])
        self.assertEqual(cal["reach_cm"], 43.0)

    def test_ruler_drop_physics_and_frame_timing(self):
        physics = calculate_ruler_drop_reaction_time(drop_distance_cm=20.0)
        self.assertEqual(physics["unit"], "ms")
        # sqrt(2 * 0.2 / 9.80665) * 1000 ~= 202.0 ms
        self.assertAlmostEqual(physics["reaction_time_ms"], 202.0, delta=0.5)

        frames = calculate_ruler_drop_reaction_time(
            release_frame=10,
            catch_frame=16,
            fps=30.0,
        )
        self.assertAlmostEqual(frames["reaction_time_ms"], 200.0, places=1)

    def test_y_balance_composite_score(self):
        score = calculate_y_balance_score(
            anterior_cm=60.0,
            posteromedial_cm=90.0,
            posterolateral_cm=90.0,
            limb_length_cm=80.0,
        )
        self.assertEqual(score["composite_score_pct"], 100.0)
        self.assertEqual(score["unit"], "% LL")

    def test_posture_verification_all_tests(self):
        standing_landmarks = {
            "right_shoulder": {"x": 0.5, "y": 0.2, "visibility": 0.95},
            "right_elbow": {"x": 0.5, "y": 0.35, "visibility": 0.95},
            "right_wrist": {"x": 0.5, "y": 0.5, "visibility": 0.95},
            "left_wrist": {"x": 0.4, "y": 0.5, "visibility": 0.95},
            "right_hip": {"x": 0.5, "y": 0.5, "visibility": 0.95},
            "right_knee": {"x": 0.5, "y": 0.72, "visibility": 0.95},
            "right_ankle": {"x": 0.5, "y": 0.92, "visibility": 0.95},
        }
        vj = evaluate_posture_for_test("vertical_jump", standing_landmarks)
        self.assertTrue(vj["positioning_passed"])

        empty = evaluate_posture_for_test("vertical_jump", {})
        self.assertFalse(empty["athlete_detected"])
        self.assertFalse(empty["positioning_passed"])

        # Bent knee should fail Sit and Reach check.
        bent_knee = dict(standing_landmarks)
        bent_knee["right_knee"] = {"x": 0.65, "y": 0.6, "visibility": 0.95}
        sr = evaluate_posture_for_test("sit_and_reach", bent_knee)
        self.assertFalse(sr["positioning_passed"])

        # Wall toss passes when both wrists are visible.
        wt = evaluate_posture_for_test("wall_toss", standing_landmarks)
        self.assertTrue(wt["positioning_passed"])

        # Feedback sanity.
        fb = build_feedback("one_rm", 80.0, "kg", exercise_id="squat")
        self.assertTrue(any("Squat" in line for line in fb))


if __name__ == "__main__":
    unittest.main()
