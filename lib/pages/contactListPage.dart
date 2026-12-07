import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ===================== MODEL =====================
class Contact {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String avatar;

  Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.avatar,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      avatar: json['avatar'],
    );
  }

  String get fullName => '$firstName $lastName';
}

// ===================== PAGE =====================
class ContactlistPage extends StatefulWidget {
  const ContactlistPage({super.key});

  @override
  State<ContactlistPage> createState() => _ContactlistPageState();
}

class _ContactlistPageState extends State<ContactlistPage> {
  List<Contact> contacts = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  Future<void> fetchContacts() async {
    try {
      var res = await http.get(
        Uri.parse('https://reqres.in/api/users?page=1'),
        headers: {'x-api-key': 'reqres_a53d7deaee7d4bc9b69558e655b0e91b'},
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        List<dynamic> list = data['data'];

        setState(() {
          contacts = list.map((item) => Contact.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Gagal, status: ${res.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact List')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final c = contacts[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(c.avatar),
                      ),
                      title: Text(c.fullName),
                      subtitle: Text(c.email),
                    );
                  },
                ),
    );
  }
}