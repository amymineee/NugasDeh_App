import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  final String token;

  const HomeScreen({Key? key, required this.token}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  bool isDark = false;

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    Provider.of<TaskProvider>(context, listen: false)
        .fetchTasks(widget.token);

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 700),
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(_controller);
    _slide = Tween<Offset>(
      begin: Offset(0, 0.2),
      end: Offset.zero,
    ).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Color(0xFFF5F6FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "NugasDeh",
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Switch(
            value: isDark,
            onChanged: (val) {
              setState(() {
                isDark = val;
              });
            },
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTaskScreen(token: widget.token),
            ),
          );

          if (result == true) {
            provider.fetchTasks(widget.token);
          }
        },
      ),

      body: provider.isLoading
          ? Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  children: [

                    // 🔍 SEARCH
                    Container(
                      margin: EdgeInsets.all(15),
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[900] : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 10)
                        ],
                      ),
                      child: TextField(
                        onChanged: provider.searchTask,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: "Cari tugas...",
                          border: InputBorder.none,
                          icon: Icon(Icons.search),
                        ),
                      ),
                    ),

                    // 🎮 LEVEL + PROGRESS + JUMLAH TUGAS
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: provider.progress),
                      duration: Duration(milliseconds: 800),
                      builder: (context, double value, _) {
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.deepPurple, Colors.purpleAccent],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurple.withOpacity(0.4),
                                blurRadius: 15,
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Level ${provider.level}",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(provider.badge,
                                  style: TextStyle(color: Colors.white70)),
                              SizedBox(height: 15),

                              // 🔥 PROGRESS ANIMASI
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: value,
                                  minHeight: 10,
                                  backgroundColor: Colors.white24,
                                  color: Colors.yellow,
                                ),
                              ),

                              SizedBox(height: 5),

                              Text("${provider.xp}%",
                                  style: TextStyle(color: Colors.white)),

                              SizedBox(height: 10),

                              // 🔥 JUMLAH TASK
                              Text(
                                "${provider.completed} / ${provider.total} Tugas Selesai",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 10),

                    // 📋 TASK LIST
                    Expanded(
                      child: provider.filteredTasks.isEmpty
                          ? Center(child: Text("Tidak ada tugas"))
                          : ListView.builder(
                              itemCount: provider.filteredTasks.length,
                              itemBuilder: (context, index) {
                                final task = provider.filteredTasks[index];

                                return AnimatedScale(
                                  scale: task.isDone ? 0.95 : 1,
                                  duration: Duration(milliseconds: 300),
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 8),
                                    padding: EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: task.isDone
                                            ? [Colors.green, Colors.teal]
                                            : [
                                                Colors.deepPurple,
                                                Colors.purple
                                              ],
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          value: task.isDone,
                                          onChanged: (_) {
                                            provider.toggleTask(task);

                                            if (task.isDone) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      "🎉 Progress bertambah!"),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                task.title,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  decoration: task.isDone
                                                      ? TextDecoration
                                                          .lineThrough
                                                      : null,
                                                ),
                                              ),
                                              SizedBox(height: 5),
                                              Text(
                                                task.description,
                                                style: TextStyle(
                                                    color: Colors.white70),
                                              ),
                                              SizedBox(height: 5),
                                              Text(
                                                provider.getCountdown(
                                                    task.deadline),
                                                style: TextStyle(
                                                    color: Colors.yellow),
                                              ),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}