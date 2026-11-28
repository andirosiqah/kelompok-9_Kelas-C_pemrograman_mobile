
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CustomBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<IconData> _icons = [
    Icons.water_drop_rounded,
    Icons.history_rounded,
    Icons.groups_rounded,
    Icons.person_rounded,
  ];

  static const List<String> _labels = [
    'Home',
    'History',
    'Friends',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(4, (index) {
          final isSelected = currentIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    width: 48,
                    height: 48,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        if (isSelected)
                          ClipPath(
                            clipper: WaterDropClipper(),
                            child: Container(
                              color: AppColors.primary,
                            ),
                          ),

                        Icon(
                          _icons[index],
                          color: isSelected
                              ? Colors.white
                              : AppColors.grey,
                          size: 25,
                        ),

                        if (index == 2)
                          Positioned(
                            top: 3,
                            right: 2,
                            child: Icon(
                              Icons.add_circle,
                              size: 14,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _labels[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class WaterDropClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(size.width * 0.5, size.height * 0.02);

    path.cubicTo(
      size.width * 0.42,
      size.height * 0.20,
      size.width * 0.10,
      size.height * 0.43,
      size.width * 0.12,
      size.height * 0.64,
    );

    path.cubicTo(
      size.width * 0.12,
      size.height * 0.86,
      size.width * 0.29,
      size.height * 0.98,
      size.width * 0.5,
      size.height * 0.98,
    );

    path.cubicTo(
      size.width * 0.71,
      size.height * 0.98,
      size.width * 0.88,
      size.height * 0.86,
      size.width * 0.88,
      size.height * 0.64,
    );

    path.cubicTo(
      size.width * 0.90,
      size.height * 0.43,
      size.width * 0.58,
      size.height * 0.20,
      size.width * 0.5,
      size.height * 0.02,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant WaterDropClipper oldClipper) {
    return false;
  }
}
