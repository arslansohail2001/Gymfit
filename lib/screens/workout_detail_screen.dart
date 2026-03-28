import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../providers/fitness_provider.dart';
import '../models/workout.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final String workoutId;

  const WorkoutDetailScreen({Key? key, required this.workoutId}) : super(key: key);

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  final TextEditingController _stepsController = TextEditingController();

  @override
  void dispose() {
    _stepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FitnessProvider>(
      builder: (context, provider, child) {
        final workout = provider.dailyWorkouts.firstWhere((w) => w.id == widget.workoutId);
        
        return Scaffold(
          appBar: AppBar(
            title: Text(workout.title, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          ),
          body: Column(
            children: [
              _buildProgressBar(workout),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    ...workout.exercises.map((e) => ExerciseCard(workoutId: workout.id, exercise: e)).toList(),
                    const SizedBox(height: 16),
                    _buildStepsInput(),
                    const SizedBox(height: 24),
                    _buildCompleteButton(context, workout, provider),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(Workout workout) {
    final progress = workout.totalExercises > 0 ? workout.completedExercises / workout.totalExercises : 0.0;
    return Container(
      color: const Color(0xFF18181B),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PROGRESS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Color(0xFFA1A1AA))),
              Text('${workout.completedExercises} OF ${workout.totalExercises} EXERCISES COMPLETED', 
                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFFB3E600))),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFF27272A),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFB3E600)),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TOTAL STEPS TODAY',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _stepsController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            hintText: 'e.g. 10000',
            hintStyle: const TextStyle(color: Color(0xFF52525B)),
            filled: true,
            fillColor: const Color(0xFF18181B),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF27272A)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFB3E600)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompleteButton(BuildContext context, Workout workout, FitnessProvider provider) {
    final isReady = provider.isWorkoutReadyToComplete(workout.id);
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isReady ? const Color(0xFFB3E600) : const Color(0xFF27272A),
          foregroundColor: isReady ? Colors.black : const Color(0xFFA1A1AA),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isReady
            ? () {
                final steps = int.tryParse(_stepsController.text) ?? 5000;
                provider.completeWorkout(workout.id, steps);
                Navigator.pop(context); // Go back to Dashboard
              }
            : null,
        child: const Text('COMPLETE WORKOUT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }
}

class ExerciseCard extends StatefulWidget {
  final String workoutId;
  final Exercise exercise;

  const ExerciseCard({Key? key, required this.workoutId, required this.exercise}) : super(key: key);

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  final TextEditingController _repsController = TextEditingController();
  VideoPlayerController? _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _repsController.text = widget.exercise.completedReps > 0 ? widget.exercise.completedReps.toString() : '';
    
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.exercise.videoUrl))
      ..initialize().then((_) {
        setState(() {}); 
      });
  }

  @override
  void dispose() {
    _repsController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FitnessProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Player
          if (_controller != null && _controller!.value.isInitialized)
            AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  VideoPlayer(_controller!),
                  IconButton(
                    iconSize: 56,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    onPressed: () {
                      setState(() {
                        if (_controller!.value.isPlaying) {
                          _controller!.pause();
                          _isPlaying = false;
                        } else {
                          _controller!.play();
                          _isPlaying = true;
                        }
                      });
                    },
                  ),
                ],
              ),
            )
          else
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(color: Colors.black, child: const Center(child: CircularProgressIndicator(color: Color(0xFFB3E600)))),
            ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.exercise.title.toUpperCase(),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('REPS (TARGET: ${widget.exercise.requiredReps})', 
                               style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Color(0xFFA1A1AA))),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                            onChanged: (val) {
                              final reps = int.tryParse(val) ?? 0;
                              provider.updateExerciseReps(widget.workoutId, widget.exercise.id, reps);
                            },
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: const TextStyle(color: Color(0xFF52525B)),
                              filled: true,
                              fillColor: const Color(0xFF09090B),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF27272A)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFFB3E600)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: () {
                        provider.markExerciseCompleted(widget.workoutId, widget.exercise.id);
                        setState(() {
                          _repsController.text = widget.exercise.requiredReps.toString();
                        });
                      },
                      child: Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.exercise.isCompleted ? const Color(0xFFB3E600) : Colors.transparent,
                          border: Border.all(
                            color: widget.exercise.isCompleted ? const Color(0xFFB3E600) : const Color(0xFF52525B),
                            width: widget.exercise.isCompleted ? 0 : 2,
                          ),
                        ),
                        child: Icon(
                          Icons.check,
                          color: widget.exercise.isCompleted ? Colors.black : const Color(0xFF52525B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
