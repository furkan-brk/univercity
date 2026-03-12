import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

class CallsModel extends StatelessWidget {
  final dynamic icon;
  final String type;
  final String typeDescription;
  const CallsModel({
    super.key,
    this.icon,
    required this.type,
    required this.typeDescription,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: CircleAvatar(
              foregroundColor: AppColors.white,
              backgroundColor: AppColors.black,
              radius: 26,
              child: Icon(icon),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10.0, left: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type, style: AppTextStyles.h5),
                Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Text(
                    typeDescription,
                    style: AppTextStyles.bodyMd,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
