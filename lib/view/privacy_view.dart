import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../custom/custom_colors.dart';

class PrivacyView extends StatelessWidget {
  final bool isPrivacy;

  const PrivacyView({super.key, required this.isPrivacy});

  static const privacyData = """
  <!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
      body {
          font-family: Arial, sans-serif;
          line-height: 1.6;
          margin: 20px;
      }

      h1, h2, p, ul, li {
          color: #ffffff;
      }

      p {
          margin-bottom: 15px;
      }
      </style>
      </head>
 <title>Privacy Policy - MOHAMMAD FARHAN HIDAYAT</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            line-height: 1.6;
            margin: 20px;
        }
        h1, h2 {
            color: #ffffff;
        }
        p {
            margin-bottom: 15px;
        }
    </style>



    <h1>Privacy Policy</h1>
    <p>Last Updated: 20 December 2025</p>
    <p>MOHAMMAD FARHAN HIDAYAT ("we", "us", or "our") respects your privacy and is committed to protecting the personal information you share with us through our iOS application ("the App"). This Privacy Policy explains how we collect, use, and disclose your information when you use the App.</p>

    <h2>1. Information We Collect</h2>
    <p>We may collect the following types of information:</p>
    <ul>
        <li><strong>Personal Information:</strong> When you register or interact with the App, we may collect information that can identify you, such as your name, email address, and other contact details.</li>
        <li><strong>Usage Data:</strong> We automatically collect data about your usage of the App, such as IP address, device information, operating system, and browsing activity within the App.</li>
        <li><strong>Cookies and Similar Technologies:</strong> We use cookies or similar tracking technologies to analyze usage and enhance user experience.</li>
    </ul>

    <h2>2. How We Use Your Information</h2>
    <p>We use the information collected for various purposes, including to:</p>
    <ul>
        <li>Provide, maintain, and improve the App's functionality and user experience.</li>
        <li>Communicate with you regarding updates, offers, and other information related to the App.</li>
        <li>Personalize and enhance user experience.</li>
        <li>Analyze and understand usage patterns to improve the App's performance.</li>
    </ul>

    <h2>3. Sharing Your Information</h2>
    <p>We may share your information with third parties in the following situations:</p>
    <ul>
        <li><strong>Service Providers:</strong> We may work with third-party service providers to facilitate our App's functionality, such as analytics providers or cloud storage providers.</li>
        <li><strong>Legal Requirements:</strong> We may disclose your information if required by law or in response to valid requests by public authorities.</li>
        <li><strong>Business Transfers:</strong> If we are involved in a merger, acquisition, or asset sale, your information may be transferred.</li>
    </ul>

    <h2>4. Data Security</h2>
    <p>We implement reasonable security measures to protect your data; however, no method of transmission over the internet or electronic storage is 100% secure. We strive to use commercially acceptable means to protect your personal information, but we cannot guarantee absolute security.</p>

    <h2>5. Your Data Privacy Rights</h2>
    <p>Depending on your location, you may have the following rights:</p>
    <ul>
        <li>The right to access or request deletion of your personal information.</li>
        <li>The right to opt out of certain processing of your data.</li>
        <li>The right to update or correct your personal information.</li>
    </ul>
    <p>Please contact us at <a href="mailto:[Email Kontak]">mfarhanhide@icloud.com</a> to exercise these rights.</p>

    <h2>6. Changes to This Privacy Policy</h2>
    <p>We may update this Privacy Policy periodically. Any changes will be reflected on this page, and we encourage you to review this Privacy Policy periodically for any updates.</p>

    <h2>7. Contact Us</h2>
    <p>If you have any questions about this Privacy Policy, please contact us at:</p>
    <p>Email: <a href="mailto:[Email Kontak]">mfarhanhide@icloud.com</a>

</p>
</html>
""";
  static const tosData = """
  <!DOCTYPE html>
  <html lang="en">
  <head>
      <meta charset="UTF-8">
      <title>Terms of Service</title>
      <style>
      body {
          font-family: Arial, sans-serif;
          line-height: 1.6;
          margin: 20px;
      }

      h1, h2, p, ul, li {
          color: #FFFFFF;
      }

      p {
          margin-bottom: 15px;
      }
      </style>
  </head>
  <body>
   <p>
    <meta charset="UTF-8">
    <meta charset="UTF-8">
</p>
<h3><span>Terms &amp; Conditions</span></h3>
<p><span><br></span></p>
<p><span>These terms and conditions applies to the MOHAMMAD FARHAN HIDAYAT app (hereby referred to as &quot;Application&quot;) for mobile devices that was created by MOHAMMAD FARHAN HIDAYAT&nbsp;(hereby referred to as &quot;Service Provider&quot;) as a Free service.</span></p>
<p><span><br></span></p>
<p><span>Upon downloading or utilizing the Application, you are automatically agreeing to the following terms. It is strongly advised that you thoroughly read and understand these terms prior to using the Application. Unauthorized copying, modification of the Application, any part of the Application, or our trademarks is strictly prohibited. Any attempts to extract the source code of the Application, translate the Application into other languages, or create derivative versions are not permitted. All trademarks, copyrights, database rights, and other intellectual property rights related to the Application remain the property of the Service Provider.</span></p>
<p><span><br></span></p>
<p><span>The Service Provider is dedicated to ensuring that the Application is as beneficial and efficient as possible. As such, they reserve the right to modify the Application or charge for their services at any time and for any reason. The Service Provider assures you that any charges for the Application or its services will be clearly communicated to you.</span></p>
<p><span><br></span></p>
<p><span>The Application stores and processes personal data that you have provided to the Service Provider in order to provide the Service. It is your responsibility to maintain the security of your phone and access to the Application. The Service Provider strongly advise against jailbreaking or rooting your phone, which involves removing software restrictions and limitations imposed by the official operating system of your device. Such actions could expose your phone to malware, viruses, malicious programs, compromise your phone&apos;s security features, and may result in the Application not functioning correctly or at all.</span></p>
<p><span><br></span></p>
<p><span>Please note that the Application utilizes third-party services that have their own Terms and Conditions. Below are the links to the Terms and Conditions of the third-party service providers used by the Application:</span></p>
<p><br></p>
<ul>
    <li><span>AdMob</span></li>
</ul>
<p><br></p>
<p><span>Please be aware that the Service Provider does not assume responsibility for certain aspects. Some functions of the Application require an active internet connection, which can be Wi-Fi or provided by your mobile network provider. The Service Provider cannot be held responsible if the Application does not function at full capacity due to lack of access to Wi-Fi or if you have exhausted your data allowance.</span></p>
<p><span><br></span></p>
<p><span>If you are using the application outside of a Wi-Fi area, please be aware that your mobile network provider&apos;s agreement terms still apply. Consequently, you may incur charges from your mobile provider for data usage during the connection to the application, or other third-party charges. By using the application, you accept responsibility for any such charges, including roaming data charges if you use the application outside of your home territory (i.e., region or country) without disabling data roaming. If you are not the bill payer for the device on which you are using the application, they assume that you have obtained permission from the bill payer.</span></p>
<p><span><br></span></p>
<p><span>Similarly, the Service Provider cannot always assume responsibility for your usage of the application. For instance, it is your responsibility to ensure that your device remains charged. If your device runs out of battery and you are unable to access the Service, the Service Provider cannot be held responsible.</span></p>
<p><span><br></span></p>
<p><span>In terms of the Service Provider&apos;s responsibility for your use of the application, it is important to note that while they strive to ensure that it is updated and accurate at all times, they do rely on third parties to provide information to them so that they can make it available to you. The Service Provider accepts no liability for any loss, direct or indirect, that you experience as a result of relying entirely on this functionality of the application.</span></p>
<p><span><br></span></p>
<p><span>The Service Provider may wish to update the application at some point. The application is currently available as per the requirements for the operating system (and for any additional systems they decide to extend the availability of the application to) may change, and you will need to download the updates if you want to continue using the application. The Service Provider does not guarantee that it will always update the application so that it is relevant to you and/or compatible with the particular operating system version installed on your device. However, you agree to always accept updates to the application when offered to you. The Service Provider may also wish to cease providing the application and may terminate its use at any time without providing termination notice to you. Unless they inform you otherwise, upon any termination, (a) the rights and licenses granted to you in these terms will end; (b) you must cease using the application, and (if necessary) delete it from your device.</span></p>
<p><span><br></span></p>
<p><span><br></span></p>
<h3><span>Changes to These Terms and Conditions</span></h3>
<p><span><br></span></p>
<p><span>The Service Provider may periodically update their Terms and Conditions. Therefore, you are advised to review this page regularly for any changes. The Service Provider will notify you of any changes by posting the new Terms and Conditions on this page.</span></p>
<p><span><br></span></p>
<p><span>These terms and conditions are effective as of 2025-12-20</span></p>
<p><span><br></span></p>
<p><span><br></span></p>
<h3><span>Contact Us</span></h3>
<p><span><br></span></p>
<p><span>If you have any questions or suggestions about the Terms and Conditions, please do not hesitate to contact the Service Provider at&nbsp;</span><a href="mailto:mfarhanhide@icloud.com"><b>mfarhanhide@icloud.com</b></a></p>
  </body>
  </html>
""";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: CustomColors.colorPrimer),
          onPressed: () async {
            if (context.mounted) Navigator.of(context).pop(); // Goes back to Menu
          },
        ),
        backgroundColor: CustomColors.colorBackground,
        title: Text(
          isPrivacy ? 'Privacy Policy' : 'Terms of Services',
          style: TextStyle(
            color: CustomColors.colorPrimer,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Html(data: isPrivacy ? privacyData : tosData),
        ),
      ),
    );
  }
}
