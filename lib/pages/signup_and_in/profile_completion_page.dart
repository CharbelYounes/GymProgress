import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness/firebase_services/database_services.dart';
import 'package:fitness/model/sharedpref_service.dart';
import 'package:fitness/model/user_model.dart';
import 'package:fitness/pages/dashboard/main_dashboard.dart';
import 'package:fitness/pages/signup_and_in/text_field.dart';
import 'package:fitness/widgets/my_elevated_button.dart';
import 'package:flutter/material.dart';

class ProfileCompletionPage extends StatefulWidget {
  const ProfileCompletionPage({
    super.key,
    required this.email,
    required this.name,
  });
  final String email;
  final String name;

  @override
  State<ProfileCompletionPage> createState() => _ProfileCompletionPageState();
}

class _ProfileCompletionPageState extends State<ProfileCompletionPage> {
  TextEditingController genderController = TextEditingController();
  TextEditingController weightController = TextEditingController();
  TextEditingController heightController = TextEditingController();
  TextEditingController ageController = TextEditingController();

  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  Future<void> _saveProfile() async {
    setState(() {
      _isLoading = true;
    });
    try {
      String userId = FirebaseAuth.instance.currentUser!.uid;
      double weight = double.parse(weightController.text);
      double height = double.parse(heightController.text);
      int age = int.parse(ageController.text);
      String gender = genderController.text;

      UserProfile updatedProfile = UserProfile(
        id: userId,
        name: widget.name,
        email: widget.email,
        height: height,
        weight: weight,
        age: age,
        gender: gender,
      );

      // Save to Firestore
      await _databaseService.saveUserProfile(updatedProfile);
      
      // Save to SharedPreferences for local rendering in MyCards
      await PrefsService.saveWeight(weight);
      await PrefsService.saveHeight(height);
      await PrefsService.saveName(widget.name);
      await PrefsService.saveAge(age);
      await PrefsService.saveGender(gender);

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile saved successfully')));
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
      }
    }
  }

  void showLoadingDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder:
          (_) => Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(20),
              child: const CircularProgressIndicator(),
            ),
          ),
    );
  }

  void hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height / 2,
            child: Image.asset('assets/images/pro1.png', fit: BoxFit.contain),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(
                  "Let’s complete your profile",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 5),
                Text(
                  "It will help us to know more about you!",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color.fromARGB(255, 128, 128, 128),
                  ),
                ),
                const SizedBox(height: 20),
                MyTextField(
                  hint: 'Choose Gender',
                  icon: const Icon(Icons.group),
                  isObesecure: false,
                  controller: genderController,
                ),
                MyTextField(
                  hint: 'Weight(Kg)',
                  icon: const Icon(Icons.monitor_weight),
                  isObesecure: false,
                  controller: weightController,
                ),
                MyTextField(
                  hint: 'Height(cm)',
                  icon: const Icon(Icons.height),
                  isObesecure: false,
                  controller: heightController,
                ),
                MyTextField(
                  hint: 'Age',
                  icon: const Icon(Icons.event),
                  isObesecure: false,
                  controller: ageController,
                ),
                const SizedBox(height: 20),
                MyElevatedButton(
                  label: "Next  >",
                  onclick: () async {
                    if (weightController.text.isEmpty || heightController.text.isEmpty || ageController.text.isEmpty) {
                       ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Please fill all fields'))
                       );
                       return;
                    }
                    showLoadingDialog(context);
                    await _saveProfile();
                    hideLoadingDialog(context);
                    if (mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainDashboardPage(),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
