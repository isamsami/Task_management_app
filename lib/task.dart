import 'package:flutter/material.dart';

//task format

class Task {
  final int? id;
  final String title;
  final String deadline;
  final String description;
  final Color colour;
  final String? img;

  Task({
    this.id,
    required this.title,
    required this.deadline,
    required this.description,
    required this.colour,
    this.img,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'deadline': deadline,
      'description': description,
      'colour': colour.toARGB32(),
      'img': img,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      deadline: (map['deadline'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      colour: Color(map['colour'] as int),
      img: map['img'] as String?,
    );
  }
}