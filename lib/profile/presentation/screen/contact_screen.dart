import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  ContactUsScreenState createState() => ContactUsScreenState();
}

class ContactUsScreenState extends State<ContactUsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          // height: MediaQuery.of(context).size.height,

          // color: Colors.yellow,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Address',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                    '423/41, Sahabharangbazar, Midnapore,\nWest Medinipur- 721101, WB, India.',
                    style: TextStyle(fontSize: 16)),
                const SizedBox(height: 32),

                const Text('Phone Number',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                const Text('(+91) 8167495756', style: TextStyle(fontSize: 16)),

                const SizedBox(height: 8),

                const SizedBox(height: 32),

                const Text('Email Address',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('rbjewellers2407@gmail.com',
                    style: TextStyle(fontSize: 16)),

                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const SizedBox(
                      width: 15,
                    ),
                    InkWell(
                        onTap: () {
                          makePhoneCall('+918167495756');
                        },
                        child: const Icon(Icons.call, size: 30,)),
                    const SizedBox(
                      width: 20,
                    ),
                    InkWell(
                        onTap: () {
                          openWhatsAppChat('+918167495756');
                        },
                        child: Image.asset('assets/icons/whatsapp.png', height: 30, width: 30,)),
                    const SizedBox(
                      width: 20,
                    ),
                    InkWell(
                        onTap: () {
                          _launchFacebook();
                        },
                        child: Image.asset('assets/icons/ic_facebook.png', height: 30, width: 30,)),

                    const SizedBox(
                      width: 20,
                    ),
                    InkWell(
                        onTap: () {
                          _launchWebsite();
                        },
                        child: Image.asset('assets/icons/ic_web.png', height: 30, width: 30,))

                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      throw 'Could not launch dialer';
    }
  }

  Future<void> openWhatsAppChat(String phone) async {
    final uri = Uri.parse(
      'https://wa.me/$phone',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch WhatsApp';
    }
  }

  Future<void> _launchFacebook() async {
    final Uri url = Uri.parse('https://www.facebook.com/rbjewellersmedinipur/'); // Replace with your link
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _launchWebsite() async {
    final Uri url = Uri.parse('https://rbjeweller.in/'); // 🔗 Replace with your URL
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}
