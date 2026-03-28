class Exercise {
  final String id;
  final String title;
  final String videoUrl;
  final int requiredReps;
  int completedReps;
  bool isCompleted;

  Exercise({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.requiredReps,
    this.completedReps = 0,
    this.isCompleted = false,
  });
}

class Workout {
  final String id;
  final String title;
  final String day;
  final String description;
  final List<Exercise> exercises;
  bool isCompleted;

  Workout({
    required this.id,
    required this.title,
    required this.day,
    required this.description,
    required this.exercises,
    this.isCompleted = false,
  });

  int get completedExercises => exercises.where((e) => e.isCompleted).length;
  int get totalExercises => exercises.length;
}

class WorkoutSession {
  final String id;
  final String workoutTitle;
  final DateTime date;
  final int totalReps;
  final int totalSteps;

  WorkoutSession({
    required this.id,
    required this.workoutTitle,
    required this.date,
    required this.totalReps,
    required this.totalSteps,
  });
}
