import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {

  final String userEmail;

  const HomePage({
    super.key,
    required this.userEmail,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final supabase = Supabase.instance.client;

  final titleController = TextEditingController();
  final descriptionController =
      TextEditingController();

  List tasks = [];

  String userName = "";

  @override
  void initState() {
    super.initState();

    fetchTasks();
    fetchUser();
  }

  Future fetchUser() async {

    final data = await supabase
        .from('users')
        .select()
        .eq('email', widget.userEmail)
        .single();
        

    if (!mounted) return;

    setState(() {

      userName = data['name'];
    });
  }

  Future fetchTasks() async {

    final data = await supabase
        .from('tasks')
        .select()
        .eq('user_email', widget.userEmail);

    if (!mounted) return;

    setState(() {

      tasks = data;
    });
  }

  Future addTask() async {

    if(titleController.text.isEmpty) return;

    await supabase.from('tasks').insert({

      'user_email': widget.userEmail,
      'title': titleController.text,
      'description': descriptionController.text,
    });

    fetchTasks();

    titleController.clear();
    descriptionController.clear();
  }

  Future deleteTask(int id) async {

    await supabase
        .from('tasks')
        .delete()
        .eq('id', id);

    fetchTasks();
  }

  Future editTask(int id) async {

    await supabase
        .from('tasks')
        .update({

          'title': titleController.text,
          'description': descriptionController.text,

        })
        .eq('id', id);

    fetchTasks();

    titleController.clear();
    descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.indigo,

        title: Text(
          "Welcome $userName",
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,

        onPressed: () {

          showDialog(
            context: context,

            builder: (context) {

              return AlertDialog(

                title: const Text("Add Task"),

                content: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    TextField(
                      controller: titleController,

                      decoration:
                          const InputDecoration(
                        hintText: "Task Title",
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller:
                          descriptionController,

                      decoration:
                          const InputDecoration(
                        hintText: "Description",
                      ),
                    ),
                  ],
                ),

                actions: [

                  ElevatedButton(
                    onPressed: () {

                      addTask();

                      Navigator.pop(context);
                    },

                    child: const Text("Add"),
                  ),
                ],
              );
            },
          );
        },

        child: const Icon(Icons.add),
      ),

      body: tasks.isEmpty
          ? const Center(
              child: Text(
                "No Tasks Yet",
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.grey,
                ),
              ),
            )

          : ListView.builder(

              padding: const EdgeInsets.all(15),

              itemCount: tasks.length,

              itemBuilder: (context, index) {

                final task = tasks[index];

                return Container(

                  margin:
                      const EdgeInsets.only(bottom: 15),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(20),

                    boxShadow: [

                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 8,
                      ),
                    ],
                  ),

                  child: ListTile(

                    leading: const CircleAvatar(
                      backgroundColor: Colors.indigo,

                      child: Icon(
                        Icons.task,
                        color: Colors.white,
                      ),
                    ),

                    title: Text(
                      task['title'],

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      task['description'] ?? "",
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,

                      children: [

                        IconButton(

                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),

                          onPressed: () {

                            titleController.text =
                                task['title'];

                            descriptionController.text =
                                task['description'] ?? "";

                            showDialog(
                              context: context,

                              builder: (context) {

                                return AlertDialog(

                                  title:
                                      const Text("Edit Task"),

                                  content: Column(
                                    mainAxisSize:
                                        MainAxisSize.min,

                                    children: [

                                      TextField(
                                        controller:
                                            titleController,

                                        decoration:
                                            const InputDecoration(
                                          hintText:
                                              "Task Title",
                                        ),
                                      ),

                                      const SizedBox(
                                          height: 10),

                                      TextField(
                                        controller:
                                            descriptionController,

                                        decoration:
                                            const InputDecoration(
                                          hintText:
                                              "Description",
                                        ),
                                      ),
                                    ],
                                  ),

                                  actions: [

                                    ElevatedButton(

                                      onPressed: () {

                                        editTask(
                                            task['id']);

                                        Navigator.pop(
                                            context);
                                      },

                                      child:
                                          const Text("Update"),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),

                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),

                          onPressed: () {
                            deleteTask(task['id']);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}