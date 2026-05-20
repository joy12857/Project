// lib/screens/register_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final supabase = Supabase.instance.client;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  Future register() async {

    if(isLoading) return;

    setState(() {
      isLoading = true;
    });

    String email = emailController.text.trim();

    String password =
        passwordController.text.trim();

    String confirmPassword =
        confirmPasswordController.text.trim();

    RegExp emailRegex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    RegExp passwordRegex = RegExp(
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).{6,}$',
    );

    if(nameController.text.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "All fields are required",
          ),
        ),
      );

      return;
    }

    if(!emailRegex.hasMatch(email)) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Invalid Email",
          ),
        ),
      );

      return;
    }

    if(!passwordRegex.hasMatch(password)) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password must contain uppercase, lowercase and number",
          ),
        ),
      );

      return;
    }

    if(password != confirmPassword) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Passwords do not match",
          ),
        ),
      );

      return;
    }

    try {

      final existingUsers = await supabase
          .from('users')
          .select()
          .eq('email', email);

      if(existingUsers.isNotEmpty){

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Email already registered",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      await supabase.auth.signUp(
        email: email,
        password: password,
      );

      await supabase.from('users').insert({

        'name': nameController.text,
        'email': email,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Verification Email Sent",
          ),
        ),
      );

      Navigator.pop(context);

    } catch (e) {

      if (!mounted) return;

      String error = e.toString();

      if(error.contains("rate limit")) {

        error =
            "Email limit exceeded. Wait a few minutes.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {

    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(
          gradient: LinearGradient(

            colors: [
              Color(0xff141E30),
              Color(0xff243B55),
            ],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(

          child: SingleChildScrollView(

            child: Padding(
              padding: const EdgeInsets.all(25),

              child: Container(

                padding: const EdgeInsets.all(25),

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),

                  borderRadius:
                      BorderRadius.circular(25),
                ),

                child: Column(
                  children: [

                    const Icon(
                      Icons.person_add,
                      size: 70,
                      color: Colors.white,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Create Account",

                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 30),

                    buildField(
                      controller: nameController,
                      hint: "Name",
                      icon: Icons.person,
                    ),

                    const SizedBox(height: 20),

                    buildField(
                      controller: emailController,
                      hint: "Email",
                      icon: Icons.email,
                    ),

                    const SizedBox(height: 20),

                    buildField(
                      controller: passwordController,
                      hint: "Password",
                      icon: Icons.lock,
                      obscure: hidePassword,

                      suffixIcon: IconButton(

                        icon: Icon(
                          hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white,
                        ),

                        onPressed: () {

                          setState(() {
                            hidePassword =
                                !hidePassword;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildField(
                      controller:
                          confirmPasswordController,

                      hint: "Confirm Password",

                      icon: Icons.lock_outline,

                      obscure: hideConfirmPassword,

                      suffixIcon: IconButton(

                        icon: Icon(
                          hideConfirmPassword
                              ? Icons.visibility
                              : Icons.visibility_off,

                          color: Colors.white,
                        ),

                        onPressed: () {

                          setState(() {

                            hideConfirmPassword =
                                !hideConfirmPassword;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: register,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.indigo,

                          padding:
                              const EdgeInsets.all(15),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15),
                          ),
                        ),

                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.indigo,
                              )
                            : const Text(
                                "Register",

                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField({

    required TextEditingController controller,
    required String hint,
    required IconData icon,

    bool obscure = false,

    Widget? suffixIcon,

  }) {

    return TextField(

      controller: controller,
      obscureText: obscure,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(

        hintText: hint,

        hintStyle: const TextStyle(
          color: Colors.white70,
        ),

        prefixIcon: Icon(
          icon,
          color: Colors.white,
        ),

        suffixIcon: suffixIcon,

        filled: true,

        fillColor:
            Colors.white.withValues(alpha: 0.2),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}