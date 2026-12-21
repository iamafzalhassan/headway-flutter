import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/di/injection_container.dart';
import 'package:headway/core/theme/app_theme.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/pages/home_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => serviceLocator<NewsCubit>()..load(),
    child: MaterialApp(
      darkTheme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      theme: AppTheme.light,
      themeMode: ThemeMode.system,
      title: 'Headway',
    ),
  );
}
