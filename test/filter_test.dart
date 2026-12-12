import 'package:flutter_test/flutter_test.dart';
import 'package:local_timesheet/ui/filter.dart';

void main() {
  test('filtr', () {
    expect(noFilter.active, isFalse);
    expect(noFilter.matches(1, null, null), isTrue);

    const Filter twoProjects = (customers: {}, projects: {2, 3}, tasks: {});
    expect(twoProjects.active, isTrue);
    expect(twoProjects.matches(1, 2, 5), isTrue);
    expect(twoProjects.matches(9, 3, null), isTrue);
    expect(twoProjects.matches(1, 4, 5), isFalse);
    // zakaznik bez projektu se pri filtru na projekt nezobrazi
    expect(twoProjects.matches(1, null, null), isFalse);

    const Filter customerAndTask = (customers: {1}, projects: {}, tasks: {7});
    expect(customerAndTask.matches(1, 2, 7), isTrue);
    expect(customerAndTask.matches(1, 2, 8), isFalse);
    expect(customerAndTask.matches(2, 2, 7), isFalse);
  });
}
