import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {

  final supabase = Supabase.instance.client;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late AnimationController animationController;

  bool isLoading = false;

  bool hidePassword = true;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    animationController.repeat(reverse: true);
  }

  Future login() async {

    if(isLoading) return;

    setState(() {
      isLoading = true;
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if(email.isEmpty || password.isEmpty) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enter Email and Password",
          ),
        ),
      );

      return;
    }

    try {

      final response =
          await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if(response.user?.emailConfirmedAt == null) {

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please verify your email first",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(
            userEmail: email,
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Invalid Email or Password",
          ),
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

    animationController.dispose();

    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(
          gradient: LinearGradient(

            colors: [
              Color.fromARGB(255, 121, 214, 158),
              Color(0xff8E2DE2),
            ],

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(

          child: SingleChildScrollView(

            child: Padding(
              padding: const EdgeInsets.all(25),

              child: Container(

                padding: const EdgeInsets.all(25),

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),

                  borderRadius:
                      BorderRadius.circular(25),

                  border: Border.all(
                    color: Colors.white30,
                  ),
                ),

                child: Column(
                  children: [

                    ScaleTransition(

                      scale: Tween<double>(
                        begin: 0.9,
                        end: 1.1,
                      ).animate(animationController),

                      child: const CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white,

                        child: Icon(
                          Icons.task_alt,
                          size: 55,
                          color: Colors.indigo,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "TASK MANAGER",

                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 35),

                    TextField(
                      controller: emailController,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(

                        hintText: "Email",

                        hintStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: const Icon(
                          Icons.email,
                          color: Colors.white,
                        ),

                        filled: true,

                        fillColor:
                            Colors.white.withValues(alpha: 0.2),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15),

                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(

                        hintText: "Password",

                        hintStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Colors.white,
                        ),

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

                        filled: true,

                        fillColor:
                            Colors.white.withValues(alpha: 0.2),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15),

                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: login,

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
                                "Login",

                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () {

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RegisterPage(),
                          ),
                        );
                      },

                      child: const Text(
                        "Create Account",

                        style: TextStyle(
                          color: Colors.white,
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
}