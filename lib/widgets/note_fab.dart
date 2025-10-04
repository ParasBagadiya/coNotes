import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/constants.dart';

class NoteFab extends StatelessWidget {
  const NoteFab({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadiusGeometry.circular(15),
        boxShadow: const [BoxShadow(color: black, offset: Offset(4, 4))],
      ),
      child: FloatingActionButton(
        onPressed: onPressed,
        child: FaIcon(FontAwesomeIcons.plus),
        backgroundColor: primary,
        foregroundColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(15),
          side: BorderSide(color: black),
        ),
      ),
    );
  }
}
