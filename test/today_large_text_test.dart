import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growup/main.dart';
import 'package:growup/state/growth_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets('cover display shows tasks before quests', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(748, 720);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GrowthStore(SharedPreferencesAsync());
    await store.load();
    await store.addGoal(
      title: '운동 습관 만들기',
      mini: '팔굽혀펴기 1개',
      more: '10분',
      max: '30분',
      path: '균형 있게',
      milestones: ['첫 주'],
    );
    await store.addTask('물 마시기');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('전설키우기')),
          body: TodayPage(store: store, onAdd: () {}, onPractice: () {}),
          bottomNavigationBar: const SizedBox(height: 80),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('오늘 할 일').hitTestable(), findsOneWidget);
    expect(find.text('물 마시기').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('today quest completes with one tap and can be edited later', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(411, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GrowthStore(SharedPreferencesAsync());
    await store.load();
    await store.addGoal(
      title: '운동 습관 만들기',
      mini: '팔굽혀펴기 1개',
      more: '10분',
      max: '30분',
      path: '균형 있게',
      milestones: [],
    );
    var practiceVisits = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimatedBuilder(
            animation: store,
            builder: (context, _) => TodayPage(
              store: store,
              onAdd: () {},
              onPractice: () => practiceVisits++,
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('운동 습관 만들기'));
    await tester.tap(find.text('운동 습관 만들기'));
    await tester.pumpAndSettle();
    expect(store.goals.single.completions[store.today], 'MINI');
    expect(store.todayDone, 1);
    expect(practiceVisits, 0);
    expect(find.text('MINI 완료'), findsOneWidget);
    await tester.tap(find.text('운동 습관 만들기'));
    await tester.pumpAndSettle();
    expect(find.text('오늘의 기록 수정'), findsOneWidget);
    await tester.tap(find.text('MORE').last);
    await tester.pumpAndSettle();
    expect(store.goals.single.completions[store.today], 'MORE');
    expect(practiceVisits, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('today page remains readable at 200 percent text size', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GrowthStore(SharedPreferencesAsync());
    await store.load();
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: TodayPage(store: store, onAdd: () {}, onPractice: () {}),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('오늘 할 일'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('오늘의 퀘스트'), 250);
    expect(find.text('오늘의 퀘스트'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gentle reminder settings fit narrow large text', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = GrowthStore(SharedPreferencesAsync());
    await store.load();
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: TodayPage(store: store, onAdd: () {}, onPractice: () {}),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('하루 한 번 알림 설정'));
    await tester.pumpAndSettle();
    expect(find.text('하루 한 번 작은 알림'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
