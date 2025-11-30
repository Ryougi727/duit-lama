import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/ui/glass/glass_background.dart';
import '../../../app/presentation/app_shell.dart';
import '../controller/onboarding_controller.dart';
import 'onboarding_step.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController pageController;
  int currentIndex = 0;

  final steps = const [
    OnboardingStep(
      icon: Icons.wallet_rounded,
      title: "Selamat Datang di Duit Lama",
      description:
          "Aplikasi finansial modern untuk mencatat pemasukan dan pengeluaranmu dengan mudah.",
    ),
    OnboardingStep(
      icon: Icons.auto_graph_rounded,
      title: "Pantau Keuangan",
      description:
          "Lihat ringkasan, grafik, dan analisa untuk membantu kamu memahami pola keuangan.",
    ),
    OnboardingStep(
      icon: Icons.category_rounded,
      title: "Atur Kategori",
      description:
          "Kelompokkan transaksi berdasarkan kategori agar lebih mudah dipahami.",
    ),
  ];

  @override
  void initState() {
    super.initState();
    pageController = PageController();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void nextPage() {
    if (currentIndex == steps.length - 1) {
      finishOnboarding();
      return;
    }

    pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void finishOnboarding() {
    final controller = context.read<OnboardingController>();
    controller.completeOnboarding();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AppShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              children: [
                // SKIP BUTTON
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: finishOnboarding,
                      child: const Text(
                        "Skip",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),

                // PAGE VIEW
                Expanded(
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: steps.length,
                    onPageChanged: (i) => setState(() => currentIndex = i),
                    itemBuilder: (_, i) => steps[i],
                  ),
                ),

                const SizedBox(height: 20),

                // DOTS INDICATOR
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    steps.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: currentIndex == i ? 22 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color:
                            currentIndex == i ? Colors.white : Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // NEXT or GET STARTED BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white12,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      currentIndex == steps.length - 1
                          ? "Mulai Sekarang"
                          : "Lanjut",
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
