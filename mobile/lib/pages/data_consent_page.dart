import 'package:flutter/material.dart';

class DataConsentPage extends StatefulWidget {
  const DataConsentPage({super.key});

  @override
  State<DataConsentPage> createState() => _DataConsentPageState();
}

class _DataConsentPageState extends State<DataConsentPage> {
  bool consentAccepted = false;

  void handleAccept() {
    if (!consentAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the consent first.')),
      );
      return;
    }
    // Here you would store consent (e.g. SharedPreferences)
    Navigator.pushNamed(context, '/login');
    // Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9FAFB), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // header
                Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(Icons.verified_user,
                          color: Colors.green.shade700, size: 36),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      
                      'Data Consent',
                      style: theme.textTheme.titleLarge!
                          .copyWith(color: Colors.green.shade900),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Before using the app, please review how we handle your data.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // scrollable content card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: Offset(0, 6))
                    ],
                  ),
                  height: MediaQuery.of(context).size.height * 0.6,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Scrollbar(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _Section(
                            icon: Icons.description_outlined,
                            iconColor: Colors.blue,
                            title: 'Purpose of Data',
                            text:
                                'We collect limited usage data to improve route safety and provide emergency support.',
                            points: [
                              'Record anonymous route usage statistics.',
                              'Enable safety alerts and panic button.',
                              'Support map accuracy and coverage analysis.',
                              'Provide contact references for emergencies.',
                            ],
                          ),
                          SizedBox(height: 20),
                          _Section(
                            icon: Icons.verified_user_outlined,
                            iconColor: Colors.amber,
                            title: 'Your Rights',
                            text:
                                'You can request access or deletion of stored data at any time by contacting project administrators.',
                          ),
                          SizedBox(height: 20),
                          _Section(
                            icon: Icons.lock_outline,
                            iconColor: Colors.purple,
                            title: 'Security',
                            text:
                                'Data is transmitted using secure connections and is not shared with third parties.',
                          ),
                          SizedBox(height: 20),
                          _NoticeBox(
                            text:
                                'Important: This application is NOT designed to collect sensitive personal information or store confidential data. Use it only for demonstration and tourism purposes.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // checkbox
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4))
                    ],
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: consentAccepted,
                        activeColor: Colors.green.shade700,
                        onChanged: (v) =>
                            setState(() => consentAccepted = v ?? false),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'I have read and accept the data consent terms.',
                          style: TextStyle(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // accept button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: handleAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 10,
                      shadowColor: Colors.green.withValues(alpha: 0.3),
                    ),
                    child: const Text(
                      'Accept and Continue',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String text;
  final List<String>? points;

  const _Section({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.text,
    this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 12),
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 52),
          child: Text(text, style: const TextStyle(color: Colors.black87)),
        ),
        if (points != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 52),
            child: Column(
              children: points!
                  .map(
                    (p) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 6, right: 8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(p,
                              style:
                                  const TextStyle(color: Colors.black87)),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ]
      ],
    );
  }
}

class _NoticeBox extends StatelessWidget {
  final String text;

  const _NoticeBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(color: Colors.green.shade900),
      ),
    );
  }
}
