import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/device_viewmodel.dart';
import '../models/device_model.dart';

class DeviceGridView extends StatefulWidget {
  const DeviceGridView({super.key});

  @override
  State<DeviceGridView> createState() => _DeviceGridViewState();
}

class _DeviceGridViewState extends State<DeviceGridView> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceViewModel>().fetchDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices Store'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DeviceViewModel>().refreshDevices();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<DeviceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.devices.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.fetchDevices();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (viewModel.devices.isEmpty) {
            return const Center(
              child: Text('No devices available'),
            );
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.refreshDevices(),
            child: Stack(
              children: [
                GridView.builder(
                  padding: const EdgeInsets.all(8.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: viewModel.devices.length,
                  itemBuilder: (context, index) {
                    return _buildDeviceCard(viewModel.devices[index]);
                  },
                ),
                if (viewModel.isLoading && viewModel.devices.isNotEmpty)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddEditDeviceDialog();
        },
        tooltip: 'Add Device',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDeviceCard(DeviceModel device) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showDeviceOptions(device);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getDeviceIcon(device.name),
                  size: 50,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  device.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              if (device.getColor() != null)
                Row(
                  children: [
                    const Icon(Icons.palette, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        device.getColor()!,
                        style:
                        const TextStyle(fontSize: 12, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              if (device.getPrice() != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    device.getPrice()!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getDeviceIcon(String name) {
    final nameLower = name.toLowerCase();
    if (nameLower.contains('iphone') || nameLower.contains('pixel')) {
      return Icons.smartphone;
    } else if (nameLower.contains('macbook') || nameLower.contains('laptop')) {
      return Icons.laptop_mac;
    } else if (nameLower.contains('ipad') || nameLower.contains('tablet')) {
      return Icons.tablet_mac;
    } else if (nameLower.contains('watch')) {
      return Icons.watch;
    } else if (nameLower.contains('airpods') || nameLower.contains('beats')) {
      return Icons.headphones;
    } else if (nameLower.contains('fold')) {
      return Icons.phone_android;
    } else {
      return Icons.devices;
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _showDeviceOptions(DeviceModel device) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(device.name),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ID: ${device.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Details:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(device.getDetails()),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showAddEditDeviceDialog(device: device);
              },
              child: const Text('Edit'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showDeleteConfirmDialog(device);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmDialog(DeviceModel device) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete ${device.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final success = await context
                  .read<DeviceViewModel>()
                  .deleteDevice(device.id);

              _showSnackbar(
                success
                    ? 'Device deleted successfully!'
                    : 'Failed to delete device.',
                isError: !success,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddEditDeviceDialog({DeviceModel? device}) {
    final _formKey = GlobalKey<FormState>();
    final bool isEditing = device != null;
    final data = device?.data ?? {};

    String findData(List<String> keys) {
      for (var key in keys) {
        if (data.containsKey(key) && data[key] != null) {
          return data[key].toString();
        }
      }
      return '';
    }

    final _nameController =
    TextEditingController(text: isEditing ? device.name : '');
    final _priceController =
    TextEditingController(text: findData(['price', 'Price']));
    final _colorController =
    TextEditingController(text: findData(['color', 'Color', 'Strap Colour']));
    final _capacityController = TextEditingController(
        text: findData(['capacity', 'Capacity', 'capacity GB', 'Capacity GB']));
    final _yearController =
    TextEditingController(text: findData(['year', 'Year']));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool isDialogLoading = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Device' : 'Add New Device'),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration:
                        const InputDecoration(labelText: 'Device Name'),
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Please enter a name'
                            : null,
                      ),
                      TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(labelText: 'Price'),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _colorController,
                        decoration: const InputDecoration(labelText: 'Color'),
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Please enter a color'
                            : null,
                      ),

                      TextFormField(
                        controller: _capacityController,
                        decoration: const InputDecoration(
                            labelText: 'Capacity (e.g., "128 GB")'),
                      ),

                      TextFormField(
                        controller: _yearController,
                        decoration: const InputDecoration(labelText: 'Year'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return null;
                          }
                          final year = int.tryParse(value);
                          if (year == null) {
                            return 'Must be a valid number';
                          }
                          if (value.length != 4 ||
                              year < 1990 ||
                              year > 2030) {
                            return 'Must be a valid 4-digit year';
                          }
                          return null;
                        },
                      ),

                      if (isDialogLoading)
                        const Padding(
                          padding: EdgeInsets.only(top: 16.0),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isDialogLoading
                      ? null
                      : () async {
                    if (_formKey.currentState!.validate()) {
                      setDialogState(() => isDialogLoading = true);

                      final name = _nameController.text;

                      final dataMap = {
                        'price': double.parse(_priceController.text),
                        'color': _colorController.text,
                      };

                      if (_capacityController.text.isNotEmpty) {
                        dataMap['capacity'] = _capacityController.text;
                      }

                      if (_yearController.text.isNotEmpty) {
                        dataMap['year'] = int.parse(_yearController.text);
                      }

                      bool success = false;
                      if (isEditing) {
                        success = await context
                            .read<DeviceViewModel>()
                            .updateDevice(device.id, name, dataMap);
                      } else {
                        success = await context
                            .read<DeviceViewModel>()
                            .addDevice(name, dataMap);
                      }

                      setDialogState(() => isDialogLoading = false);

                      if (success) {
                        Navigator.of(ctx).pop();
                        _showSnackbar(
                          'Device ${isEditing ? 'updated' : 'added'} successfully!',
                        );
                      } else {
                        _showSnackbar(
                          'Failed to ${isEditing ? 'update' : 'add'} device.',
                          isError: true,
                        );
                      }
                    }
                  },
                  child: Text(isEditing ? 'Update' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}