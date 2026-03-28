import 'package:flutter/foundation.dart';
import '../models/workout.dart';

class FitnessProvider with ChangeNotifier {
  // Global Stats mimicking Daily Gym Gains
  int _workoutsCompleted = 0;
  int _totalReps = 0;
  int _totalSteps = 0;
  int _currentStreak = 0;

  final List<WorkoutSession> _history = [];
  
  final List<Workout> _dailyWorkouts = [
    Workout(
      id: 'w1',
      title: 'MONDAY POWER MIX',
      day: 'MONDAY',
      description: 'Start your week strong with a mix of upper body and core.',
      exercises: [
        Exercise(
          id: 'e1_w1',
          title: 'Push-Ups',
          videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          requiredReps: 20,
        ),
        Exercise(
          id: 'e2_w1',
          title: 'Jump Rope',
          videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          requiredReps: 50,
        ),
      ],
    ),
    Workout(
      id: 'w2',
      title: 'LOWER BODY BLAST',
      day: 'TUESDAY',
      description: 'Focus on legs and glutes to build lower body strength.',
      exercises: [
        Exercise(
          id: 'e1_w2',
          title: 'Squats',
          videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          requiredReps: 30,
        ),
        Exercise(
          id: 'e2_w2',
          title: 'Burpees',
          videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          requiredReps: 15,
        ),
      ],
    ),
    Workout(
      id: 'w3',
      title: 'CORE & MORE',
      day: 'WEDNESDAY',
      description: 'Mid-week core killer.',
      exercises: [
        Exercise(
          id: 'e1_w3',
          title: 'Crunches',
          videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          requiredReps: 40,
        ),
      ],
    ),
  ];

  int get workoutsCompleted => _workoutsCompleted;
  int get totalReps => _totalReps;
  int get totalSteps => _totalSteps;
  int get currentStreak => _currentStreak;

  List<Workout> get dailyWorkouts => _dailyWorkouts;
  List<WorkoutSession> get history => _history;

  void updateExerciseReps(String workoutId, String exerciseId, int reps) {
    final wIndex = _dailyWorkouts.indexWhere((w) => w.id == workoutId);
    if (wIndex == -1) return;
    final eIndex = _dailyWorkouts[wIndex].exercises.indexWhere((e) => e.id == exerciseId);
    if (eIndex == -1) return;

    _dailyWorkouts[wIndex].exercises[eIndex].completedReps = reps;
    notifyListeners();
  }

  void markExerciseCompleted(String workoutId, String exerciseId) {
    final wIndex = _dailyWorkouts.indexWhere((w) => w.id == workoutId);
    if (wIndex == -1) return;
    final eIndex = _dailyWorkouts[wIndex].exercises.indexWhere((e) => e.id == exerciseId);
    if (eIndex == -1) return;

    _dailyWorkouts[wIndex].exercises[eIndex].isCompleted = true;
    _dailyWorkouts[wIndex].exercises[eIndex].completedReps = _dailyWorkouts[wIndex].exercises[eIndex].requiredReps;
    notifyListeners();
  }

  void completeWorkout(String workoutId, int stepsAdded) {
    final wIndex = _dailyWorkouts.indexWhere((w) => w.id == workoutId);
    if (wIndex == -1) return;

    final workout = _dailyWorkouts[wIndex];

    int repsThisSession = 0;
    for (var ex in workout.exercises) {
      repsThisSession += ex.completedReps;
      // Reset exercise states so user can replay the workout later if they want
      ex.completedReps = 0;
      ex.isCompleted = false;
    }

    _workoutsCompleted++;
    _totalReps += repsThisSession;
    _totalSteps += stepsAdded;
    _currentStreak++; // Simplified streak logic

    _history.insert(0, 
      WorkoutSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        workoutTitle: workout.title,
        date: DateTime.now(),
        totalReps: repsThisSession,
        totalSteps: stepsAdded,
      ),
    );

    notifyListeners();
  }

  bool isWorkoutReadyToComplete(String workoutId) {
    final wIndex = _dailyWorkouts.indexWhere((w) => w.id == workoutId);
    if (wIndex == -1) return false;
    return _dailyWorkouts[wIndex].exercises.every((e) => e.isCompleted);
  }
}
