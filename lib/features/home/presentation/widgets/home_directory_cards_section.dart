import 'package:flutter/material.dart';
import 'circle_directory_card.dart';
import 'district_directory_card.dart';

class HomeDirectoryCardsSection extends StatelessWidget {
  const HomeDirectoryCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: CircleDirectoryCard()),
          SizedBox(width: 12),
          Expanded(child: DistrictDirectoryCard()),
        ],
      ),
    );
  }
}
