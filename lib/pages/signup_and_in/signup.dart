import 'package:fitness/firebase_services/auth_services.dart';
// import 'package:fitness/model/user_model.dart';
import 'package:fitness/pages/signup_and_in/login_page.dart';
import 'package:fitness/pages/signup_and_in/profile_completion_page.dart';
import 'package:fitness/pages/signup_and_in/text_field.dart';
import 'package:fitness/widgets/custom_button.dart';
import 'package:fitness/widgets/my_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// The Signup page allows new users to create an account.
class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  // Controllers to manage the text input for signup fields.
  TextEditingController nameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailCotroller = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  
  // State variables for user interaction.
  String name = '';
  bool checkValue = false; // Manages the privacy policy checkbox.

  // Helper method to show a SnackBar with a message.
  void showSnackbar(String? msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg!)));
    }
  }

  // Method to handle the registration logic using Firebase Auth.
  Future<void> register() async {
    try {
      // DEMO BYPASS: Use anonymous sign-in to avoid reCAPTCHA/Configuration issues
      debugPrint("Attempting anonymous sign-in for demo...");
      await FirebaseAuth.instance.signInAnonymously();
      debugPrint("Anonymous sign-in successful");
      
      // Original code commented out for demo
      /*
      await authServices.value.signup(
        email: emailCotroller.text.trim(),
        pass: passwordController.text.trim(),
      );
      */
    } on FirebaseAuthException catch (e) {
      // Show error message if registration fails.
      debugPrint("Auth error during bypass: ${e.message}");
      showSnackbar("Demo Auth Note: ${e.message}");
    } catch (e) {
      debugPrint("General error during bypass: $e");
    }
  }

  // Displays a non-dismissible loading dialog during async operations.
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

  // Closes the loading dialog.
  void hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Header and Input Fields section.
                  Column(
                    children: [
                      const SizedBox(height: 30),
                      Text(
                        "Hey There,",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        "Create An Account",
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      // Custom text fields for user information.
                      MyTextField(
                        hint: 'First Name',
                        controller: nameController,
                        icon: const Icon(Icons.person_4_outlined),
                        isObesecure: false,
                      ),
                      MyTextField(
                        hint: "Last Name",
                        icon: const Icon(Icons.person_4_outlined),
                        isObesecure: false,
                        controller: lastNameController,
                      ),
                      MyTextField(
                        hint: 'Email',
                        icon: const Icon(Icons.email_outlined),
                        isObesecure: false,
                        controller: emailCotroller,
                      ),
                      MyTextField(
                        hint: 'Password',
                        icon: const Icon(Icons.lock_outline),
                        isObesecure: true,
                        controller: passwordController,
                      ),
                      // Privacy policy acceptance row.
                      Row(
                        children: [
                          Checkbox(
                            value: checkValue,
                            onChanged: (value) {
                              setState(() {
                                checkValue = value ?? false;
                              });
                            },
                          ),
                          const Expanded(
                            child: Text(
                              "By continuing you accept our Privacy Policy and Term of Use",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Actions section: Register button, Social login, and Login link.
                  Column(
                    children: [
                      MyElevatedButton(
                        label: 'Register',
                        onclick: () async {
                          // Validation logic before attempting registration.
                          if (nameController.text.trim() == '') {
                            showSnackbar("Please Provide name");
                          } else if (checkValue == false) {
                            showSnackbar('Accept our Privacy and Policy');
                          } else if (emailCotroller.text == '') {
                            showSnackbar('Please Provide An Email');
                          } else if (passwordController.text == '') {
                            showSnackbar('Please Provide a Password');
                          } else {
                            // Perform registration with loading indicators.
                            showLoadingDialog(context);
                            await register();
                            hideLoadingDialog(context);
                            
                            // Navigate to Profile Completion after successful signup.
                            if (mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => ProfileCompletionPage(
                                        email: emailCotroller.text,
                                        name:
                                            '${nameController.text.trim()} ${lastNameController.text.trim()}',
                                      ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      // "or" separator for social logins.
                      const Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Colors.grey,
                              thickness: 1,
                              endIndent: 10,
                            ),
                          ),
                          Text(
                            "or",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Colors.grey,
                              thickness: 1,
                              indent: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Social login buttons.
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomButton(path: 'assets/images/gg.png', d: 23),
                          SizedBox(width: 20),
                          CustomButton(path: 'assets/images/fb.png', d: 28),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Link to navigate to the Login page.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already Have An Account?'),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginPage(),
                                ),
                              );
                            },
                            child: Text(
                              "Login",
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.purple),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
