import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final user = FirebaseAuth.instance.currentUser;
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  // addNote(){

  //     }
  TextEditingController noteController = TextEditingController();
  TextEditingController newNoteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    CollectionReference notes = firestore.collection('notes');
    addNote(String title) {
      notes.add({'title': title, "createdAt": FieldValue.serverTimestamp()});
    }

    return Scaffold(
      appBar: AppBar(title: Text("HomeScreen")),
      body: StreamBuilder<QuerySnapshot>(
        stream: notes.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, response) {
          if (response.hasError) return Text("Error : ${response.error}");
          if (response.hasData == false) return Text("NO Data , Add Notes");
          if (response.connectionState == ConnectionState.waiting)
            return CircularProgressIndicator();

          final docs = response.data!.docs;
          // final docss = snapshot.data!.docs;
          if (docs.isEmpty)
            return Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    addNote("Note ${DateTime.now()}");
                  },
                  child: Text("Add Note"),
                ),
                Text("No Notes yet"),
              ],
            );

          return Column(
            children: [
              TextField(
                controller: noteController,
                decoration: InputDecoration(border: OutlineInputBorder()),
              ),
              ElevatedButton(
                onPressed: () {
                  addNote(noteController.text);
                  noteController.clear();
                },
                child: Text("Add Note"),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(data['title']),
                      subtitle: Text(docs[index].id),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () async {
                              await notes.doc(docs[index].id).delete();
                            },
                            icon: Icon(Icons.delete),
                          ),
                          IconButton(
                            onPressed: () {
                              newNoteController.text = data['title'];
                              updateNotePopUp(context, notes, docs, index);
                            },
                            icon: Icon(Icons.edit),
                          ),
                        ],
                      ),
                      // trailing: Text(data['createdAt'].toString()),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<dynamic> updateNotePopUp(
    BuildContext context,
    CollectionReference<Object?> notes,
    List<QueryDocumentSnapshot<Object?>> docs,
    int index,
  ) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newNoteController,
              decoration: InputDecoration(border: OutlineInputBorder()),
            ),
            ElevatedButton(
              onPressed: () {
                // notes.doc(docs[index].id).update({
                //   'title': newNoteController.text,
                //   'createdAt': FieldValue.serverTimestamp(),
                // });
                notes.doc(docs[index].id).set({'title':newNoteController.text}, SetOptions(merge:true ));
                Navigator.pop(context);
              },
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}
