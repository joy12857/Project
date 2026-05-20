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

  Future register() async {

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    RegExp emailRegex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    RegExp passwordRegex = RegExp(
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).{6,}$',
    );

    if(nameController.text.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("All fields are required"),
        ),
      );

      return;
    }

    if(!emailRegex.hasMatch(email)) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid Email Format"),
        ),
      );

      return;
    }

    if(!passwordRegex.hasMatch(password)) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password needs uppercase, lowercase and number",
          ),
        ),
      );

      return;
    }

    try {

      await supabase.auth.signUp(

        email: email,
        password: password,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Registration Successful. Verify Email.",
          ),
        ),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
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
                  color: Colors.white.withOpacity(0.12),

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
                      obscure: true,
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

                        child: const Text(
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

        filled: true,
        fillColor: Colors.white.withOpacity(0.2),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}