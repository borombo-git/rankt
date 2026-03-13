import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/features/home/home_view_model.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class HomeView extends LazxView<HomeViewModel> {
  @override
  HomeViewModel getViewModel() => HomeViewModel();

  @override
  Widget build(BuildContext context, HomeViewModel viewModel) {
    return Scaffold(
      body: Center(
        child: Text('Rankt', style: AppTypography.logo),
      ),
    );
  }
}
