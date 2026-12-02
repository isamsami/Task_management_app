import 'package:flutter/material.dart';

//task format

class Task {
  final String title;
  final String deadline;
  final String description;
  final Color colour;

  Task({
    required this.title,
    required this.deadline,
    required this.description,
    required this.colour,
  });
}