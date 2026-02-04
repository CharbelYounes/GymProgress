import 'package:fitness/pages/dashboard/workout_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WorkOut extends StatelessWidget {
  const WorkOut({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout Plans"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _buildWorkoutCategory(
            context,
            title: "Full Body Blast",
            subtitle: "12 Exercises • 45 Min",
            imagePath: "assets/images/men10.png",
            description: "A high-intensity full body workout designed to burn fat and build lean muscle across all major muscle groups.",
            exercises: [
              "Jumping Jacks (2 mins)",
              "Push-ups (3 sets of 15)",
              "Bodyweight Squats (3 sets of 20)",
              "Plank (3 sets of 60s)",
              "Lunges (3 sets of 12 per leg)",
              "Burpees (3 sets of 10)",
              "Mountain Climbers (3 sets of 30s)",
              "Dumbbell Rows (if available)",
            ],
          ),
          _buildWorkoutCategory(
            context,
            title: "Upper Body Strength",
            subtitle: "8 Exercises • 35 Min",
            imagePath: "assets/images/men10.png",
            description: "Focus on building strength in your chest, back, shoulders, and arms. Ideal for improving upper body posture and power.",
            exercises: [
              "Bench Press / Floor Press",
              "Pull-ups or Lat Pulldowns",
              "Overhead Shoulder Press",
              "Bicep Curls",
              "Tricep Dips",
              "Lateral Raises",
              "Bent Over Rows",
            ],
          ),
          _buildWorkoutCategory(
            context,
            title: "Lower Body & Glutes",
            subtitle: "10 Exercises • 40 Min",
            imagePath: "assets/images/men10.png",
            description: "Target your quads, hamstrings, and glutes with this powerful leg day routine.",
            exercises: [
              "Goblet Squats",
              "Romanian Deadlifts",
              "Leg Press",
              "Calf Raises",
              "Glute Bridges",
              "Walking Lunges",
              "Step-ups",
            ],
          ),
          _buildWorkoutCategory(
            context,
            title: "Core & Abs",
            subtitle: "6 Exercises • 20 Min",
            imagePath: "assets/images/men10.png",
            description: "Strengthen your midsection and improve stability with these targeted core movements.",
            exercises: [
              "Crunches",
              "Leg Raises",
              "Russian Twists",
              "Bicycle Crunches",
              "Side Planks",
              "V-Sits",
            ],
          ),
          _buildWorkoutCategory(
            context,
            title: "Yoga & Flexibility",
            subtitle: "15 Poses • 30 Min",
            imagePath: "assets/images/men10.png",
            description: "A relaxing session focused on improving mobility, reducing muscle tension, and mental clarity.",
            exercises: [
              "Downward Dog",
              "Cobra Pose",
              "Child's Pose",
              "Warrior I & II",
              "Cat-Cow Stretch",
              "Tree Pose",
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCategory(BuildContext context, {
    required String title,
    required String subtitle,
    required String imagePath,
    required String description,
    required List<String> exercises,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkoutDetailPage(
                title: title,
                imagePath: imagePath,
                description: description,
                exercises: exercises,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(imagePath, width: 80, height: 80, fit: BoxFit.cover),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
