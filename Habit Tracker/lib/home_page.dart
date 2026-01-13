import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser!;
  late final CollectionReference habitsCollection;
  final _habitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    habitsCollection = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('habits');
  }

  void addNewHabit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("New Habit", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: _habitController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "e.g., Drink Water",
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_habitController.text.isNotEmpty) {
                habitsCollection.add({
                  'name': _habitController.text,
                  'isCompleted': false,
                  'streak': 0, // Start with 0 streak
                  'lastCompleted': null, // No date yet
                  'timestamp': FieldValue.serverTimestamp(),
                });
                _habitController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.deepPurpleAccent),
            ),
          ),
        ],
      ),
    );
  }

  // --- STREAK LOGIC ---
  void toggleHabit(
    String docId,
    bool currentStatus,
    int currentStreak,
    Timestamp? lastCompleted,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool newStatus = !currentStatus;
    int newStreak = currentStreak;

    if (newStatus) {
      // CHECKING IT OFF (Done)
      if (lastCompleted == null) {
        newStreak = 1; // First time ever
      } else {
        final lastDate = lastCompleted.toDate();
        final lastDateStripped = DateTime(
          lastDate.year,
          lastDate.month,
          lastDate.day,
        );

        if (lastDateStripped.isAtSameMomentAs(
          today.subtract(const Duration(days: 1)),
        )) {
          newStreak += 1; // Did it yesterday? Streak increases!
        } else if (lastDateStripped.isAtSameMomentAs(today)) {
          newStreak = currentStreak; // Did it today? Keep same.
        } else {
          newStreak = 1; // Missed a day? Reset.
        }
      }

      // Update with new status, streak, and time
      habitsCollection.doc(docId).update({
        'isCompleted': true,
        'streak': newStreak,
        'lastCompleted': FieldValue.serverTimestamp(),
      });
    } else {
      // UNCHECKING (Undo)
      newStreak = currentStreak > 0 ? currentStreak - 1 : 0;

      // Update status and streak only (don't update time)
      habitsCollection.doc(docId).update({
        'isCompleted': false,
        'streak': newStreak,
      });
    }
  }

  void deleteHabit(String docId) {
    habitsCollection.doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        title: const Text(
          "My Habits",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: addNewHabit,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder(
        stream: habitsCollection
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final habits = snapshot.data!.docs;

          // Progress Calculation
          final totalHabits = habits.length;
          final completedHabits = habits
              .where((doc) => doc['isCompleted'] == true)
              .length;
          final double progress = totalHabits == 0
              ? 0
              : (completedHabits / totalHabits);

          if (habits.isEmpty) {
            return const Center(
              child: Text(
                "No habits yet. Start today!",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return Column(
            children: [
              // PROGRESS BAR
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Today's Progress",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${(progress * 100).toInt()}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.deepPurple.shade300,
                        valueColor: const AlwaysStoppedAnimation(
                          Colors.greenAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // HABIT LIST
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView.builder(
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      // Safely access data map
                      final Map<String, dynamic> data =
                          habit.data() as Map<String, dynamic>;

                      final String docId = habit.id;
                      final String name = data['name'];
                      final bool isCompleted = data['isCompleted'];

                      // Safely get streak (defaults to 0 if missing)
                      final int streak = data['streak'] ?? 0;
                      final Timestamp? lastCompleted = data['lastCompleted'];

                      return Dismissible(
                        key: Key(docId),
                        background: Container(
                          color: Colors.red.shade400,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) => deleteHabit(docId),
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            title: Text(
                              name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isCompleted
                                    ? Colors.grey
                                    : Colors.black87,
                              ),
                            ),
                            // STREAK UI
                            subtitle: streak > 0
                                ? Row(
                                    children: [
                                      const Icon(
                                        Icons.local_fire_department,
                                        color: Colors.orange,
                                        size: 20,
                                      ),
                                      Text(
                                        " $streak Day Streak!",
                                        style: const TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Text("Start your streak today!"),
                            trailing: Checkbox(
                              activeColor: Colors.deepPurple,
                              value: isCompleted,
                              onChanged: (value) => toggleHabit(
                                docId,
                                isCompleted,
                                streak,
                                lastCompleted,
                              ),
                              shape: const CircleBorder(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
