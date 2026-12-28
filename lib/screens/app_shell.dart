import 'package:flutter/material.dart';

import '../models/reading.dart';
import '../services/mqtt_service.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final mqtt = MqttService();

  final hostController = TextEditingController(
    text: 'test.mosquitto.org',
  );

  final topicController = TextEditingController(
    text: 'smartbr/readings',
  );

  final readings = <Reading>[];

  int tab = 0;
  bool connected = false;
  bool connecting = false;

  @override
  void dispose() {
    mqtt.disconnect();
    hostController.dispose();
    topicController.dispose();
    super.dispose();
  }

  Future<void> toggleConnection() async {
    if (connected || connecting) {
      mqtt.disconnect();

      setState(() {
        connected = false;
        connecting = false;
      });

      return;
    }

    setState(() => connecting = true);

    await mqtt.connect(
      host: hostController.text.trim(),
      topic: topicController.text.trim(),

      onStatus: (value) {
        if (mounted) {
          setState(() {
            connected = value;
            connecting = false;
          });
        }
      },

      onReading: (reading) {
        if (mounted) {
          setState(() => readings.insert(0, reading));
        }
      },
    );

    if (mounted && !connected) {
      setState(() => connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),

      simplePage(
        'التنبيهات',
        'ستظهر هنا التنبيهات عند وصول قراءات غير معتادة.',
      ),

      simplePage(
        'السجل',
        readings.isEmpty
            ? 'لا توجد قراءات بعد.'
            : readings.map((r) =>
                'الشمال ${r.left.toStringAsFixed(1)}° | '
                'اليمين ${r.right.toStringAsFixed(1)}° | '
                'الفرق ${r.difference.toStringAsFixed(1)}°'
              ).join('\n\n'),
      ),

      simplePage(
        'ملفي',
        'Smart-BR Health Monitoring\n\n'
        'هذا التطبيق نموذج مشروع تخرج للمتابعة وليس أداة تشخيص طبي.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الحمالة الذكية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Color(0xFFF7DCEB),
            child: Icon(
              Icons.favorite,
              color: Colors.pink,
            ),
          ),
        ),
      ),

      body: pages[tab],

      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) {
          setState(() => tab = v);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none),
            label: 'التنبيهات',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'السجل',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'ملفي',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    final latest = readings.isEmpty ? null : readings.first;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF8DCEB),
                Color(0xFFFFF0F6),
              ],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart-BR',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF713B60),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'متابعة التغيرات الحرارية عبر اتصال Wi-Fi',
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        card(
          'حالة الاتصال',
          connected
              ? 'متصل عبر MQTT'
              : connecting
                  ? 'جاري الاتصال…'
                  : 'غير متصل',
          connected ? Icons.wifi : Icons.wifi_off,
        ),

        const SizedBox(height: 12),

        card(
          'درجة الحرارة الحالية',
          latest == null
              ? 'في انتظار القراءات'
              : 'الشمال ${latest.left.toStringAsFixed(1)}°C | '
                'اليمين ${latest.right.toStringAsFixed(1)}°C',
          Icons.thermostat,
        ),

        const SizedBox(height: 12),

        card(
          'فرق الحرارة',
          latest == null
              ? 'لا توجد قراءة بعد'
              : '${latest.difference.toStringAsFixed(2)} °C',
          Icons.compare_arrows,
        ),

        const SizedBox(height: 20),

        const Text(
          'إعداد اتصال الوسيط عبر الإنترنت',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: hostController,
          decoration: const InputDecoration(
            labelText: 'MQTT Broker / Host',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 10),

        TextField(
          controller: topicController,
          decoration: const InputDecoration(
            labelText: 'Topic',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 12),

        FilledButton.icon(
          onPressed: toggleConnection,
          icon: Icon(
            connected ? Icons.link_off : Icons.wifi,
          ),
          label: Text(
            connected
                ? 'قطع الاتصال'
                : connecting
                    ? 'جاري الاتصال…'
                    : 'اتصال عبر Wi-Fi',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB6538B),
            padding: const EdgeInsets.all(15),
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'تنبيه: يجب أن يستخدم Wokwi نفس عنوان MQTT Broker '
          'ونفس Topic لإرسال القراءات.',
        ),

        const SizedBox(height: 8),

        const Text(
          'هذا نموذج متابعة تجريبي وليس جهازاً طبياً للتشخيص.',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }

  Widget card(String title, String value, IconData icon) {
    return Card(
      elevation: 1,
      color: const Color(0xFFFFF0F6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF8A4772),
          size: 30,
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget simplePage(String title, String body) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          color: const Color(0xFFFFF0F6),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              body,
              style: const TextStyle(
                fontSize: 17,
                height: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
