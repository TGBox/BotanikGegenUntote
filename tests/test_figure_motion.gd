extends RefCounted

## Unit tests for the movement state of the puppets.

const STEP: float = 1.0 / 60.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


## The rules run in fixed steps, so fast screens see frames without movement.
func test_walk_survives_frames_without_movement() -> bool:
	var motion: FigureMotion = FigureMotion.new()
	for frame: int in range(60):
		motion.advance(STEP * 0.4, false, 1.0, float(frame / 3) * -0.01)
	var walking: float = motion.walk
	for _frame: int in range(60):
		motion.advance(STEP, false, 1.0, motion.stride)
	return (
		_assert_true(is_equal_approx(walking, 1.0), "Uneven frames must not interrupt the walk")
		and _assert_true(is_zero_approx(motion.walk), "A standing figure must stop walking")
	)


func test_started_attack_is_finished_once() -> bool:
	var motion: FigureMotion = FigureMotion.new()
	motion.advance(STEP, true, 1.0, 0.0)
	motion.advance(STEP, false, 1.0, 0.0)
	var is_running: bool = motion.attack_phase > 0.0
	for _frame: int in range(90):
		motion.advance(STEP, false, 1.0, 0.0)
	return (
		_assert_true(is_running, "An attack must go on after its prey is gone")
		and _assert_true(is_zero_approx(motion.attack_phase), "An attack must end without a new prey")
	)


func test_figure_turns_back_and_faces_ahead_again() -> bool:
	var motion: FigureMotion = FigureMotion.new()
	for frame: int in range(30):
		motion.advance(STEP, false, 1.0, frame * -0.04)
	var running_back: float = motion.facing
	for _frame: int in range(60):
		motion.advance(STEP, false, 1.0, motion.stride)
	return (
		_assert_true(is_equal_approx(running_back, -1.0), "A figure must look where it runs")
		and _assert_true(is_equal_approx(motion.facing, 1.0), "A resting figure must look ahead")
	)


func test_limb_never_leaves_its_reach() -> bool:
	var lengths: Vector2 = Vector2(17.0, 16.0)
	var target: Vector2 = Vector2(6.0, 25.0)
	var knee: Vector2 = PuppetBrush.joint_between(Vector2.ZERO, target, lengths, 1.0)
	return (
		_assert_true(is_equal_approx(knee.length(), lengths.x), "The upper part must keep its length")
		and _assert_true(absf(knee.distance_to(target) - lengths.y) < 0.01, "The lower part must meet the target")
	)
