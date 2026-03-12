import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/profile/screens/profile_list_screen.dart';

class SearchBox extends StatelessWidget {
  const SearchBox({
    required Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => ProfileList()));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10.0),
        height: 50.0,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.input),
          color: AppColors.inputFill,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Text(
                'Search',
                style: AppTextStyles.searchHint,
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(10.0),
              child: Icon(
                Icons.search,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
