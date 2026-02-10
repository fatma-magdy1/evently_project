import 'package:evently_c17/ui/model/on_boarding_model.dart';
import 'package:evently_c17/ui/utils/app_assets.dart';
import 'package:evently_c17/ui/utils/app_colors.dart';
import 'package:evently_c17/ui/utils/app_styles.dart';
import 'package:evently_c17/ui/screens/login/login_screen.dart';
import 'package:flutter/material.dart';

class OnBoardingScreen extends StatefulWidget {
  static const String routeName = "on_boarding";

  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController pageController = PageController();
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {

    List<OnBoardingModel> pages = [
      OnBoardingModel(
          image: AppAssets.evently,
          title: "Personalize Your Experience",
          desc: "Choose your preferred theme and language to get started with a comfortable, tailored experience that suits your style."),
      OnBoardingModel(
          image: AppAssets.creative,
          title: "Find Events That Inspire You",
          desc: "Dive into a world of events crafted to fit your unique interests. Explore workshops, networking, and more."),
      OnBoardingModel(
          image: AppAssets.group,
          title: "Find Events That Inspire You",
          desc: "Dive into a world of events crafted to fit your unique interests. Whether you're into live music, art workshops, professional networking, or simply discovering new experiences, we have something for everyone. Our curated recommendations will help you explore, connect, and make the most of every opportunity around you"),
      OnBoardingModel(
          image: AppAssets.creative2,
          title: "Effortless Event Planning",
          desc: "Take the hassle out of organizing events with our all-in-one planning tools. From setting up invites and managing RSVPs to scheduling reminders and coordinating details, we’ve got you covered. Plan with ease and focus on what matters – creating an unforgettable experience for you and your guests."),
      OnBoardingModel(
          image: AppAssets.illustraion,
          title: "Connect with Friends & Share Moments",
          desc: "Make every event memorable by sharing the experience with others. Our platform lets you invite friends, keep everyone in the loop, and celebrate moments together. Capture and share the excitement with your network, so you can relive the highlights and cherish the memories."),
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Image.asset(AppAssets.appLogo, height: 40),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => currentIndex = index),
                itemBuilder: (context, index) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
                          Image.asset(pages[index].image, height: 300, fit: BoxFit.contain),
                          const SizedBox(height: 24),
                          Text(
                            pages[index].title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.blue24SemiBold,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            pages[index].desc,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.grey14Regular,
                          ),

                          // تخصيص الصفحة الأولى فقط
                          if (index == 0) ...[
                            const SizedBox(height: 30),
                            buildPreferenceRow("Language", "assets/images/EG.png", isIcon: false),
                            const SizedBox(height: 20),
                            buildPreferenceRow("Theme", "", isIcon: true),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            buildNavigationRow(pages.length),
          ],
        ),
      ),
    );
  }

  // ودجت مساعدة لصفوف اللغة والثيم
  Widget buildPreferenceRow(String title, String imagePath, {bool isIcon = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.blue24SemiBold),
        isIcon
            ? Icon(Icons.dark_mode_outlined, color: AppColors.blue, size: 30)
            : Image.asset(imagePath, width: 35, errorBuilder: (c, e, s) => Icon(Icons.language, color: AppColors.blue)),
      ],
    );
  }

  Widget buildNavigationRow(int count) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // الزرار العريض الأساسي
          InkWell(
            onTap: () {
              if (currentIndex < count - 1) {
                pageController.nextPage(
                    duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
              } else {
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              }
            },
            child: Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: Text(
                currentIndex == 0 ? "Let's Start" : "Next",
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // الـ Dots والـ Back
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              currentIndex > 0
                  ? InkWell(
                onTap: () => pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.blue)),
                  child: Icon(Icons.arrow_back, color: AppColors.blue, size: 20),
                ),
              )
                  : const SizedBox(width: 40),

              Row(
                children: List.generate(count, (index) => buildDot(index)),
              ),

              const SizedBox(width: 40), // للتوازن
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 8,
      width: currentIndex == index ? 24 : 8,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: currentIndex == index ? AppColors.blue : Colors.grey.shade400,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}