import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fitness_provider.dart';
import 'workout_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final String userName;
  const DashboardScreen({Key? key, this.userName = 'CHAMP'}) : super(key: key);

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'GOOD MORNING';
    } else if (hour < 17) {
      return 'GOOD AFTERNOON';
    } else {
      return 'GOOD EVENING';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DAILY GAINS', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${_getGreeting()}, $userName!',
                  style: const TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.w900, 
                    color: Color(0xFFB3E600),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'DASHBOARD',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 2.0, 
                    color: Colors.white
                  ),
                ),
                const SizedBox(height: 16),
                _buildMetricsGrid(context, provider),
                const SizedBox(height: 32),
                const Text(
                  'TODAY\'S WORKOUT',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 2.0, 
                    color: Colors.white
                  ),
                ),
                const SizedBox(height: 16),
                _buildTodaysWorkoutCard(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, FitnessProvider provider) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.3,
      children: [
        _buildMetricCard('WORKOUTS', '${provider.workoutsCompleted}', Icons.fitness_center),
        _buildMetricCard('TOTAL REPS', '${provider.totalReps}', Icons.repeat),
        _buildMetricCard('TOTAL STEPS', '${provider.totalSteps}', Icons.directions_walk),
        _buildMetricCard('STREAK', '${provider.currentStreak} DAYS', Icons.local_fire_department, isHighlight: true),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, {bool isHighlight = false}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: isHighlight ? const Color(0xFFB3E600) : const Color(0xFFA1A1AA)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: Color(0xFFA1A1AA),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: isHighlight ? const Color(0xFFB3E600) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysWorkoutCard(BuildContext context, FitnessProvider provider) {
    if (provider.dailyWorkouts.isEmpty) return const SizedBox();
    final workout = provider.dailyWorkouts.first;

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
