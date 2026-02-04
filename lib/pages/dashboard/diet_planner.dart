import 'package:fitness/model/sharedpref_service.dart';
import 'package:fitness/pages/signup_and_in/text_field.dart';
import 'package:fitness/widgets/my_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DietPlanner extends StatefulWidget {
  const DietPlanner({super.key});

  @override
  State<DietPlanner> createState() => _DietPlannerState();
}

class _DietPlannerState extends State<DietPlanner> {
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _goalController = TextEditingController();

  bool _isLoading = false;
  String _dietPlan = "";
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initAsync();
  }

  Future<void> _initAsync() async {
    if (!dotenv.isInitialized) {
      try {
        await dotenv.load(fileName: ".env");
      } catch (e) {
        debugPrint("DietPlanner: Dotenv failed to load: $e");
      }
    }

    try {
      final age = await PrefsService.getAge();
      final gender = await PrefsService.getGender();
      final height = await PrefsService.getHeight();
      final weight = await PrefsService.getWeight();

      if (mounted) {
        setState(() {
          _ageController.text = age != 0 ? age.toString() : "";
          _genderController.text = gender;
          _heightController.text = height != 0 ? height.toString() : "";
          _weightController.text = weight != 0 ? weight.toString() : "";
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isInitialized = true);
    }
  }

  String? _findApiKey() {
    final possibleNames = ['API_KEY', 'GEMINI_API_KEY', 'api_key', 'API_key'];
    for (var name in possibleNames) {
      if (dotenv.env.containsKey(name) && dotenv.env[name]!.isNotEmpty) {
        return dotenv.env[name];
      }
    }
    return null;
  }

  Future<void> _generateDietPlan() async {
    final String? apiKey = _findApiKey();
    
    const String modelId = "gemini-3-flash-preview"; 
    const String apiUrl = "https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent";

    if (apiKey == null || apiKey.isEmpty) {
      setState(() => _dietPlan = "Error: API key not found in .env.");
      return;
    }

    setState(() {
      _isLoading = true;
      _dietPlan = "Generating your personalized diet plan with Gemini 3 Flash...";
    });

    try {
      final prompt = "Act as a professional nutritionist. Provide a detailed 1-day meal plan (Breakfast, Lunch, Dinner, and 2 Snacks) for a user with the following profile: "
          "Age: ${_ageController.text}, Gender: ${_genderController.text}, Weight: ${_weightController.text}kg, Height: ${_heightController.text}cm. "
          "Goal: ${_goalController.text}. "
          "Format the response using clean, well-structured Markdown. Use headings for meals and bullet points for items.";
      
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{"parts": [{"text": prompt}]}]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          setState(() {
            _dietPlan = data['candidates'][0]['content']['parts'][0]['text'];
            _isLoading = false;
          });
        } else {
          throw "No content generated.";
        }
      } else {
        final errorData = jsonDecode(response.body);
        String msg = errorData['error']?['message'] ?? 'Status: ${response.statusCode}';
        throw "API Error: $msg";
      }
    } catch (e) {
      setState(() {
        _dietPlan = "Error: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("AI Diet Planner"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Tell us about yourself for a custom plan",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 15),
            MyTextField(controller: _ageController, hint: 'Age', icon: const Icon(Icons.cake), isObesecure: false),
            MyTextField(controller: _genderController, hint: 'Gender', icon: const Icon(Icons.person), isObesecure: false),
            MyTextField(controller: _heightController, hint: 'Height (cm)', icon: const Icon(Icons.height), isObesecure: false),
            MyTextField(controller: _weightController, hint: 'Weight (kg)', icon: const Icon(Icons.monitor_weight), isObesecure: false),
            MyTextField(controller: _goalController, hint: 'Goal', icon: const Icon(Icons.flag), isObesecure: false),
            const SizedBox(height: 20),
            MyElevatedButton(
              label: _isLoading ? 'Generating...' : 'Generate AI Plan',
              onclick: _isLoading ? null : _generateDietPlan,
            ),
            const SizedBox(height: 30),
            if (_dietPlan.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Your Personalized Plan:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: MarkdownBody(
                  data: _dietPlan,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                    p: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    );
  }
}
