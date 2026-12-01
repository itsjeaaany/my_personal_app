import 'package:flutter_test/flutter_test.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/viewmodels/search_viewmodel.dart';

// Unit tests for logic that doesn't need Firebase.
void main() {
  test('email check', () {
    expect(AuthViewModel.isValidEmail('bea.santos@gmail.com'), isTrue);
    expect(AuthViewModel.isValidEmail('bea@'), isFalse);
  });

  test('password strength', () {
    expect(AuthViewModel.checkPassword('').score, 0);
    expect(AuthViewModel.checkPassword('abc').score, 1);
    expect(AuthViewModel.checkPassword('booknest2026').ok, isTrue);
  });

  test('story progress', () {
    const s = Story(title: 'Ulan', read: 18, total: 42);
    expect(s.percent, 43);
    expect(s.chapterText, 'Chapter 18 of 42');
  });

  test('search filters by text and status', () {
    final vm = SearchViewModel();
    const all = [
      Story(title: 'Noli Me Tángere', author: 'José Rizal', status: StoryStatus.finished),
      Story(title: 'Ulan sa Session Road', status: StoryStatus.reading),
    ];
    vm.setQuery('rizal');
    expect(vm.results(all).length, 1);
    vm.setQuery('');
    vm.toggleStatus(StoryStatus.reading);
    expect(vm.results(all).single.title, 'Ulan sa Session Road');
  });
}
