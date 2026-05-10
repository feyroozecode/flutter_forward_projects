import 'package:flutter/material.dart';
import 'package:task_app/person.dart';

class PersonList extends StatefulWidget {
  const PersonList({super.key});

  @override
  State<PersonList> createState() => _PersonListState();
}

class _PersonListState extends State<PersonList> {

 final List<Person> _persons =  [
    Person(name: "Ali", email: "ali@example.com"),
    Person(name: "Idrissa", email: "idrissa@example.com", phone: "123456789"),
    Person(name: "Jamila", email: "jamila@example.com", phone: "123456789"),
  ];



  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(title: Text('Person List')),
      body: ListView.builder(
        itemCount: _persons.length,
        itemBuilder: (context, index) {
          final person = _persons[index];
          
          return ListTile(
            leading: Icon(Icons.person),
            title: Text(person.name),
            subtitle: Row(
              children: [
                Text(person.email),
                person.phone != null 
                ?  Text(" - ${person.phone}") : const Text(""),
              ],
            ),
          );
        },
      ),
    );
  }
}
