import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/services/connection_service.dart';
import '../themes/app_theme.dart';

class ConnectionStatusWidget extends StatelessWidget {
  const ConnectionStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connectionService = ConnectionService.instance;
      final isConnected = connectionService.isFirebaseConnected && 
                         connectionService.isAuthConnected;
      
      if (isConnected) {
        return const SizedBox.shrink(); // Hide when connected
      }
      
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          border: Border(
            bottom: BorderSide(
              color: Colors.orange.shade300,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: Colors.orange.shade700,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    connectionService.connectionStatus,
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (!connectionService.isFirebaseConnected)
                    Text(
                      'Database unavailable - Some features may not work',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => connectionService.retryConnection(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.orange.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class ConnectionStatusIndicator extends StatelessWidget {
  const ConnectionStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connectionService = ConnectionService.instance;
      final isFirebaseConnected = connectionService.isFirebaseConnected;
      final isAuthConnected = connectionService.isAuthConnected;
      
      Color indicatorColor;
      IconData indicatorIcon;
      String tooltip;
      
      if (isFirebaseConnected && isAuthConnected) {
        indicatorColor = Colors.green;
        indicatorIcon = Icons.cloud_done;
        tooltip = 'All services connected';
      } else if (isFirebaseConnected || isAuthConnected) {
        indicatorColor = Colors.orange;
        indicatorIcon = Icons.cloud_sync;
        tooltip = 'Partial connection';
      } else {
        indicatorColor = Colors.red;
        indicatorIcon = Icons.cloud_off;
        tooltip = 'Services unavailable';
      }
      
      return Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: indicatorColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: indicatorColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            indicatorIcon,
            color: indicatorColor,
            size: 16,
          ),
        ),
      );
    });
  }
}

class DetailedConnectionStatus extends StatelessWidget {
  const DetailedConnectionStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connectionService = ConnectionService.instance;
      
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.network_check,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Connection Status',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Firebase Connection
              _buildStatusRow(
                'Firebase Database',
                connectionService.isFirebaseConnected,
                Icons.storage,
              ),
              const SizedBox(height: 8),
              
              // Auth Connection
              _buildStatusRow(
                'Authentication',
                connectionService.isAuthConnected,
                Icons.security,
              ),
              const SizedBox(height: 16),
              
              // Overall Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  connectionService.connectionStatus,
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => connectionService.checkConnection(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Check Connection'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => connectionService.retryConnection(),
                      icon: const Icon(Icons.sync),
                      label: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
  
  Widget _buildStatusRow(String label, bool isConnected, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: isConnected ? Colors.green : Colors.red,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isConnected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isConnected ? 'Connected' : 'Disconnected',
            style: TextStyle(
              color: isConnected ? Colors.green.shade700 : Colors.red.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
