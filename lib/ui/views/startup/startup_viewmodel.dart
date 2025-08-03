import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();

  Future<void> runStartupLogic() async {
    // Simulate app initialization
    await Future.delayed(const Duration(seconds: 1));
    
    // Navigate to main view
    await _navigationService.replaceWithMainView();
  }
}