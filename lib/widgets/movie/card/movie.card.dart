// ignore_for_file: sized_box_for_whitespace

import 'package:flutter/material.dart';

class MovieCard extends StatelessWidget {
  final GestureTapCallback? onTap;

  const MovieCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text("movie title"),
                Text("release date"),
                Text("image")
              ],
            ),
          ),
        ),
      ),
    );
  }
}