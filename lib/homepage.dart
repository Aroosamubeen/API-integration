import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_ap/model.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late Future<List<UserDetails>> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = getUser();
  }

  Future<List<UserDetails>> getUser() async {
    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users'),
          headers: {
          'Authorization':
          'kpf1GkRwbqiRRlq3DvlyQfaDEtBdqiwT1z5L6fnPtSU0TMAipno5GbYL'
          });
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return (data as List).map((json) => UserDetails.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("User Details List",style: TextStyle(
        fontSize: 25,
              color: Colors.blue
      ),)),
      body: FutureBuilder<List<UserDetails>>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            List<UserDetails> users = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
              itemCount: users.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.cyan,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      getText('ID: ', users[index].id.toString()),
                      const SizedBox(height: 5),
                      getText('Name: ', users[index].name.toString()),
                      const SizedBox(height: 5),
                      getText('Username: ', users[index].username.toString()),
                      const SizedBox(height: 5),
                      getText('Email: ', users[index].email.toString()),
                      const SizedBox(height: 5),
                      getText('Phone: ', users[index].phone.toString()),
                      const SizedBox(height: 5),
                      getText('website: ', users[index].website.toString()),
                    ],
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text("No data found"));
          }
        },
      ),
    );
  }

  Widget getText(String fieldName, String content) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: fieldName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        TextSpan(
          text: content,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ]),
    );
  }
}
