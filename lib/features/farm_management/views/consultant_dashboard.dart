import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/update_checker_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/user_model.dart';
import '../controllers/farm_controller.dart';
import '../models/farm_model.dart';
import '../../schedules/views/farm_schedules_view.dart';
import '../../schedules/views/template_creation_view.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../../schedules/models/schedule_template_model.dart';
import '../../schedules/repositories/schedule_repository.dart';
import '../../auth/views/about_developers_view.dart';

class ConsultantDashboard extends ConsumerStatefulWidget {
  const ConsultantDashboard({super.key});

  @override
  ConsumerState<ConsultantDashboard> createState() => _ConsultantDashboardState();
}

class _ConsultantDashboardState extends ConsumerState<ConsultantDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdates();
    });
  }

  Future<void> _checkForUpdates() async {
    final apkUrl = await ref.read(updateCheckerServiceProvider).checkForUpdate();
    if (apkUrl != null && mounted) {
      _showUpdateDialog(apkUrl);
    }
  }

  void _showUpdateDialog(String apkUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Available'),
          content: const Text('A new version of AgroHut is ready. Please update to continue.'),
          actions: [
            ElevatedButton(
              onPressed: () async {
                final Uri url = Uri.parse(apkUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not launch the update URL.')),
                    );
                  }
                }
              },
              child: const Text('Update Now'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final farmsAsync = ref.watch(consultantFarmsStreamProvider);
    final templatesAsync = ref.watch(templatesStreamProvider);
    final farmersAsync = ref.watch(farmersStreamProvider);
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Consultant Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutDevelopersView()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
          )
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Templates', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TemplateCreationView())),
                    icon: const Icon(Icons.add),
                    label: const Text('New Template'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: templatesAsync.when(
              data: (templates) {
                if (templates.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('No templates created yet.', style: TextStyle(color: Colors.grey)),
                  );
                }
                return SizedBox(
                  height: 145,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: templates.length,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemBuilder: (context, index) {
                      final template = templates[index];
                      return Card(
                        child: Stack(
                          children: [
                            Container(
                              width: 140,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.assignment, color: Colors.blue),
                                  const SizedBox(height: 8),
                                  Text(
                                    template.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Consumer(
                                    builder: (context, ref, child) {
                                      final userAsync = ref.watch(userStreamProvider(template.createdBy));
                                      return userAsync.when(
                                        data: (user) => Text(
                                          'By: ${user?.name ?? "Unknown"}',
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        loading: () => const SizedBox(height: 10, width: 10, child: CircularProgressIndicator(strokeWidth: 1)),
                                        error: (_, __) => const Text('By: Unknown', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _showEditTemplateDialog(context, ref, template),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Padding(padding: const EdgeInsets.all(16), child: Text('Error: $err')),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Managed Farms', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_business, color: Colors.green),
                    onPressed: () => _showAddFarmDialog(context, ref),
                  ),
                ],
              ),
            ),
          ),
          farmsAsync.when(
            data: (farms) {
              if (farms.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No farms managed yet.', style: TextStyle(color: Colors.grey))),
                );
              }

              return farmersAsync.when(
                data: (farmers) {
                  // Group farms by farmerUid
                  final Map<String, List<FarmModel>> groupedFarms = {};
                  for (var farm in farms) {
                    groupedFarms.putIfAbsent(farm.farmerUid, () => []).add(farm);
                  }

                  final farmerList = groupedFarms.keys.toList();

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final farmerUid = farmerList[index];
                        final farmerFarms = groupedFarms[farmerUid]!;
                        final farmer = farmers.firstWhere((f) => f.uid == farmerUid, orElse: () => UserModel(uid: farmerUid, name: 'Unknown Farmer', role: 'farmer', contactDetails: ''));

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ExpansionTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(farmer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(farmer.contactDetails),
                            children: farmerFarms.map((farm) {
                              return ListTile(
                                leading: const Icon(Icons.agriculture, color: Colors.green),
                                title: Text(farm.cropType),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${farm.location} • Size: ${farm.tunnelSize}'),
                                    const SizedBox(height: 2),
                                    Consumer(
                                      builder: (context, ref, child) {
                                        final userAsync = ref.watch(userStreamProvider(farm.consultantUid));
                                        return userAsync.when(
                                          data: (user) => Text(
                                            'Consultant: ${user?.name ?? "Unknown"}',
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          loading: () => const SizedBox(height: 10, width: 10, child: CircularProgressIndicator(strokeWidth: 1)),
                                          error: (_, __) => const Text('Consultant: Unknown', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => _showDeleteConfirmation(context, ref, farm.farmId),
                                    ),
                                    const Icon(Icons.chevron_right),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => FarmSchedulesView(farmId: farm.farmId)),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        );
                      },
                      childCount: farmerList.length,
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
                error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error loading farmers: $err'))),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
            error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, String farmId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Farm'),
          content: const Text('Are you sure you want to delete this farm? This action cannot be undone.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref.read(farmControllerProvider.notifier).deleteFarm(farmId);
                navigator.pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showEditTemplateDialog(BuildContext context, WidgetRef ref, ScheduleTemplateModel template) async {
    final nameCtrl = TextEditingController(text: template.name);
    final days = await ref.read(scheduleRepositoryProvider).getTemplateDays(template.templateId);
    
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Template'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Template Name')),
                      const SizedBox(height: 16),
                      const Text('Schedule Days', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...days.map((day) => Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 12, child: Text('${day.dayNumber}', style: const TextStyle(fontSize: 10))),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: TextEditingController(text: day.applicationDetails)..selection = TextSelection.fromPosition(TextPosition(offset: day.applicationDetails.length)),
                                onChanged: (val) {
                                  final index = days.indexOf(day);
                                  days[index] = day.copyWith(applicationDetails: val);
                                },
                                decoration: const InputDecoration(hintText: 'Chemicals/Tasks'),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    final updatedTemplate = template.copyWith(name: nameCtrl.text);
                    await ref.read(scheduleControllerProvider.notifier).updateTemplate(updatedTemplate, days);
                    navigator.pop();
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _showAddFarmDialog(BuildContext context, WidgetRef ref) {
    String? selectedFarmerUid;
    final locationCtrl = TextEditingController();
    final sizeCtrl = TextEditingController();
    final cropCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Farm'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final farmersAsync = ref.watch(farmersStreamProvider);
                    return farmersAsync.when(
                      data: (farmers) => Autocomplete<UserModel>(
                        displayStringForOption: (UserModel option) => '${option.name} (${option.contactDetails})',
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text == '') {
                            return const Iterable<UserModel>.empty();
                          }
                          return farmers.where((UserModel option) {
                            return option.name.toLowerCase().contains(textEditingValue.text.toLowerCase()) ||
                                   option.contactDetails.toLowerCase().contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (UserModel selection) {
                          selectedFarmerUid = selection.uid;
                        },
                        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                          return TextField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              labelText: 'Search Farmer (Name or Contact)',
                              prefixIcon: Icon(Icons.search),
                            ),
                          );
                        },
                      ),
                      loading: () => const CircularProgressIndicator(),
                      error: (err, stack) => Text('Error loading farmers: $err'),
                    );
                  },
                ),
                TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
                TextField(controller: sizeCtrl, decoration: const InputDecoration(labelText: 'Tunnel Size')),
                TextField(controller: cropCtrl, decoration: const InputDecoration(labelText: 'Crop Type')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedFarmerUid == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a farmer')),
                  );
                  return;
                }
                final navigator = Navigator.of(context);
                await ref.read(farmControllerProvider.notifier).createFarm(
                  farmerUid: selectedFarmerUid!,
                  location: locationCtrl.text,
                  tunnelSize: sizeCtrl.text,
                  cropType: cropCtrl.text,
                );
                navigator.pop();
              },
              child: const Text('Add'),
            )
          ],
        );
      },
    );
  }
}
