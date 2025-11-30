import 'package:flutter/material.dart';
import '../../../services/local_storage/hive_service.dart';

class OnboardingController with ChangeNotifier {
  bool _isCompleted = false;
  bool get isCompleted => _isCompleted;

  Future<void> loadStatus() async {
    _isCompleted = HiveService.getOnboardingCompleted();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _isCompleted = true;
    await HiveService.setOnboardingCompleted(true);
    notifyListeners();
  }
}
