import 'package:flutter/material.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import 'package:projectchat/core/network/no_internet_screen.dart';
import 'package:projectchat/data/services/connectivity_service.dart';

/// Wraps child widget and shows NoInternetScreen when offline
class ConnectivityGate extends StatefulWidget {
  final Widget child;
  const ConnectivityGate({super.key, required this.child});

  @override
  State<ConnectivityGate> createState() => _ConnectivityGateState();
}

class _ConnectivityGateState extends State<ConnectivityGate> {
  bool? _previousConnected;

  @override
  void initState() {
    super.initState();
    _previousConnected = ConnectivityService.instance.isConnected;
    ConnectivityService.instance.addListener(_onConnectivityChanged);
  }

  @override
  void dispose() {
    ConnectivityService.instance.removeListener(_onConnectivityChanged);
    super.dispose();
  }

  void _onConnectivityChanged() {
    final current = ConnectivityService.instance.isConnected;
    if (_previousConnected != null && _previousConnected != current) {
      if (!current) {
        AppToast.error('No internet connection');
      } else {
        AppToast.success('Back online');
      }
    }
    _previousConnected = current;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = ConnectivityService.instance.isConnected;
    if (!isConnected) {
      return const NoInternetScreen();
    }
    return widget.child;
  }
}
