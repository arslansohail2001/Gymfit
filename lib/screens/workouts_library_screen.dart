import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fitness_provider.dart';
import '../models/workout.dart';
import 'workout_detail_screen.dart';

class WorkoutsLibraryScreen extends StatelessWidget {
  const WorkoutsLibraryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WORKOUTS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          final workouts = provider.dailyWorkouts;
          if (workouts.isEmpty) {
            return const Center(
              child: Text(
                'NO WORKOUTS AVAILABLE',
                style: TextStyle(color: Color(0xFFA1A1AA), letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildWorkoutCard(context, workout),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, Workout workout) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkoutDetailScreen(workoutId: workout.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    workout.day,
                    style: const TextStyle(
                      color: Color(0xFFB3E600),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 12,
                    ),
                  ),
                  const Icon(Icons.bolt, color: Color(0xFFB3E600)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                workout.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                workout.description,
                style: const TextStyle(color: Color(0xFFA1A1AA)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.format_list_bulleted, size: 16, color: Color(0xFFA1A1AA)),
                  const SizedBox(width: 8),
                  Text(
                    '${workout.totalExercises} EXERCISES',
                    style: const TextStyle(
                      color: Color(0xFFA1A1AA),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
