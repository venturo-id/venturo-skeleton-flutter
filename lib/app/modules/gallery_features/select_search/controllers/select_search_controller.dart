import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/selection_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/shared/models/select_option.dart';

class SelectSearchController extends BaseController {
  static const _countries = [
    'Indonesia',
    'Malaysia',
    'Singapore',
    'Thailand',
    'Vietnam',
    'Philippines',
    'Japan',
    'South Korea',
    'China',
    'India',
    'Australia',
    'New Zealand',
    'United States',
    'Canada',
    'United Kingdom',
    'Germany',
    'France',
    'Netherlands',
    'Spain',
    'Italy',
    'Brazil',
    'Argentina',
    'Mexico',
    'South Africa',
    'Egypt',
    'Nigeria',
    'Kenya',
    'Saudi Arabia',
    'United Arab Emirates',
    'Turkey',
  ];

  static const _tags = [
    'Flutter',
    'Dart',
    'Kotlin',
    'Swift',
    'React Native',
    'TypeScript',
    'Python',
    'Go',
    'Rust',
    'Java',
    'C++',
    'GraphQL',
  ];

  final Rxn<String> selectedCountry = Rxn<String>();
  final RxList<String> selectedTags = <String>[].obs;

  Future<void> pickCountry() async {
    final result = await SelectionBottomSheet.single<String>(
      title: 'Select country',
      options: _countries
          .map((c) => SelectOption(value: c, label: c))
          .toList(),
      selected: selectedCountry.value,
      searchHint: 'Search countries…',
    );
    if (result != null) {
      selectedCountry.value = result;
      AppSnackbar.success('Selected: $result');
    }
  }

  Future<void> pickTags() async {
    final result = await SelectionBottomSheet.multiple<String>(
      title: 'Select tech tags',
      options: _tags
          .map((t) => SelectOption(value: t, label: t))
          .toList(),
      selected: selectedTags.toList(),
      searchHint: 'Search tags…',
    );
    if (result != null) {
      selectedTags.assignAll(result);
    }
  }
}
