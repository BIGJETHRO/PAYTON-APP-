import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:payment_app/constants/color_constants.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "Legal Documents",
          style: GoogleFonts.instrumentSans(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context); // Pops the current page
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0), // Add padding for better sizing
            child: SvgPicture.asset(
              "assets/images/out-back.svg",
              width: 24, // Adjust width as needed
              height: 24, // Adjust height as needed
              fit: BoxFit.contain,
              matchTextDirection: true,
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(
              LineAwesomeIcons.file_alt_solid,
              color: basePurple,
            ),
            title: Text('Privacy policy'),
            subtitle: Text('Read more about our privacy policy'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(LineAwesomeIcons.file_alt_solid, color: basePurple),
            title: Text('End User License Agreement'),
            subtitle: Text('Read more about our End User License Agreement'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => TermsAndConditionsPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(LineAwesomeIcons.file_alt_solid, color: basePurple),
            title: Text('Terms and Conditions'),
            subtitle: Text('Read more about our Terms and Conditions'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => TermsAndConditionsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "Privacy Policy",
          style: GoogleFonts.instrumentSans(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context); // Pops the current page
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0), // Add padding for better sizing
            child: SvgPicture.asset(
              "assets/images/out-back.svg",
              width: 24, // Adjust width as needed
              height: 24, // Adjust height as needed
              fit: BoxFit.contain,
              matchTextDirection: true,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'PRIVACY POLICY OF PAYTON',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'PAYTON operates the http://payton.jitssolutions.com website, which provides the SERVICE.',
            ),
            SizedBox(height: 10),
            Text(
              'This page is used to inform website visitors regarding our policies with the collection, use, and disclosure of Personal Information if anyone decides to use our services, the paytonjit@gmail.com website.',
            ),
            SizedBox(height: 10),
            Text(
              'If you choose to use our Services, then you agree to the collection and use of information in relation with this policy. The Personal Information that we collect are used for providing and improving the Services. We will not use or share your information with anyone except as described in this Privacy Policy.',
            ),
            SizedBox(height: 10),
            Text(
              'The terms used in this Privacy Policy have the same meanings as in our Terms and Conditions, which is accessible at http://payton.jitssolutions.com, unless otherwise defined in this Privacy Policy.',
            ),
            SizedBox(height: 10),
            Text(
              'INFORMATION COLLECTION AND USE',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'For a better experience while using our Services, we may require you to provide us with certain personally identifiable information, including but not limited to your name, phone number, and email address. The information that we collect will be used to contact or identify you.',
            ),
            SizedBox(height: 10),
            Text(
              'LOG DATA',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We want to inform you that whenever you visit our Service, we collect information that your browser sends to us that is called Log Data. This Log Data may include information such as your computer\'s Internet Protocol ("IP") address, browser version, pages of our Service that you visit, the time and date of your visit, the time spent on our website, and other statistics.',
            ),
            SizedBox(height: 10),
            Text(
              'COOKIES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Cookies are files with small amount of data that is commonly used an anonymous unique identifier. These are sent to your browser from the website that you visit and are stored on your computer\'s hard drive.',
            ),
            SizedBox(height: 10),
            Text(
              'Our website uses these "cookies" to collect information and to improve our Services. You have the option to either accept or refuse these cookies, and know when a cookie is being sent to your computer. If you choose to refuse our cookies, you may not be able to use some portions of our Service.',
            ),
            SizedBox(height: 10),
            Text(
              'SERVICE PROVIDERS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We may employ third-party companies and individuals due to the following reasons:',
            ),
            SizedBox(height: 10),
            Text(
              'To facilitate our Services;\nTo provide the Services on our behalf;\nTo perform Service-related services; or\nTo assist us in analyzing how our Services are used.',
            ),
            SizedBox(height: 10),
            Text(
              'We want to inform our Service users that these third parties have access to your Personal Information. The reason is to perform the tasks assigned to them on our behalf. However, they are obligated not to disclose or use the information for any other purpose.',
            ),
            SizedBox(height: 10),
            Text(
              'SECURITY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We value your trust in providing us your Personal Information, thus we are striving to use commercially acceptable means of protecting it. But remember that no method of transmission over the internet, or method of electronic storage is 100% secure and reliable, and we cannot guarantee its absolute security.',
            ),
            SizedBox(height: 10),
            Text(
              'LINKS TO OTHER SITES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Our Services may contain links to other sites. If you click on a third-party link, you will be directed to that site. Note that these external sites are not operated by us. Therefore, we strongly advise you to review the Privacy Policy of these websites. We have no control over, and assume no responsibility for the content, privacy policies, or practices of any third-party sites or services.',
            ),
            SizedBox(height: 10),
            Text(
              'CHILDREN’S PRIVACY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Our Services do not address anyone under the age of 13. We do not knowingly collect personal identifiable information from children under 13. In the case we discover that a child under 13 has provided us with personal information, we immediately delete this from our servers. If you are a parent or guardian and you are aware that your child has provided us with personal information, please contact us so that we will be able to do necessary actions.',
            ),
            SizedBox(height: 10),
            Text(
              'CHANGES TO THIS PRIVACY POLICY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We may update our Privacy Policy from time to time. Thus, we advise you to review this page periodically for any changes. We will notify you of any changes by posting the new Privacy Policy on this page. These changes are effective immediately, after they are posted on this page.',
            ),
            SizedBox(height: 10),
            Text(
              'Our Privacy Policy was created with the help of the Privacy Policy Template.',
            ),
          ],
        ),
      ),
    );
  }
}

class TermsAndConditionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          "End User License Agreement",
          style: GoogleFonts.instrumentSans(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context); // Pops the current page
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0), // Add padding for better sizing
            child: SvgPicture.asset(
              "assets/images/out-back.svg",
              width: 24, // Adjust width as needed
              height: 24, // Adjust height as needed
              fit: BoxFit.contain,
              matchTextDirection: true,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'END USER LICENSE AGREEMENT (EULA)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '1. SCOPE OF THE END USER AGREEMENT',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '1.1. PAYTON hereby grants to the Licensee a non-assignable and non-exclusive right to use the Software in accordance with the terms and conditions set out in this EULA solely for the Licensee’s own internal business operations. The license is effective upon installation by the Licensee and remains in force until termination by either party.',
            ),
            SizedBox(height: 10),
            Text(
              '1.2. The Software is a standard product. It shall be the sole responsibility of the Licensee to ensure that the functions of the Software fulfill the requirements and expectations of the Licensee.',
            ),
            SizedBox(height: 10),
            Text(
              '1.3. The Licensee’s right to use the Software requires that the Licensee has accepted the terms and conditions in this EULA. The license gives the Licensee the right to use the Software for one physical person or one legal entity.',
            ),
            SizedBox(height: 10),
            Text(
              '1.4. The Licensee agrees that PAYTON may audit the Licensee\'s use of the Software for compliance with this EULA at any time, upon reasonable notice. In the event that such an audit reveals any use of the Software by the Licensee other than in full compliance with the terms of this EULA, the Licensee shall compensate PAYTON for all reasonable expenses related to such an audit in addition to any other liabilities the Licensee may incur as a result of such non-compliance.',
            ),
            SizedBox(height: 10),
            Text(
              '2. INTELLECTUAL PROPERTY RIGHTS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '2.1. The Licensee shall obtain no rights to the Software. PAYTON retains all intellectual property rights to the Software, updates, documentation, and all data enclosed in it, including, but not limited to, copyright, trademarks and other rights, titles and interests in the Software.',
            ),
            SizedBox(height: 10),
            Text(
              '2.2. The Licensee is not permitted to publish the Software without the explicit, written consent of PAYTON. This also applies to any documentation delivered by PAYTON.',
            ),
            SizedBox(height: 10),
            Text(
              '2.3. The Licensee may not reverse engineer, decompile, or disassemble the Software except when otherwise allowed by mandatory statutory provisions. The Licensee shall always notify PAYTON in writing in advance of such acts.',
            ),
            SizedBox(height: 10),
            Text(
              '2.4. Upon an infringement of PAYTON’s intellectual property rights, PAYTON shall be entitled to terminate this Agreement for cause and bring immediate legal actions against the infringer.',
            ),
            SizedBox(height: 10),
            Text(
              '3. USE OF THE SOFTWARE',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '3.1. By installing, copying, or otherwise using the Software, the Licensee agrees to be bound by the terms of this EULA.',
            ),
            SizedBox(height: 10),
            Text(
              '3.2. The Licensee acknowledges that the use of the Software would require connection to the Internet.',
            ),
            SizedBox(height: 10),
            Text(
              '3.3. The Licensee alone is responsible for the backup of all data, configurations, and settings stored in the Software.',
            ),
            SizedBox(height: 10),
            Text(
              '4. USE OF THE SOFTWARE WITH ONLINE SERVICES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '4.1. When using the PAYTON online services, data are transferred to and from the service. This data is not stored or logged by PAYTON. The Licensee accepts that PAYTON can have access to data as part of a support incident, preventive troubleshooting, debugging, or other activities to ensure stable operation of the PAYTON online services. PAYTON may collect telemetry data about usage of the software for performance, optimization, improvement, and statistics.',
            ),
            SizedBox(height: 10),
            Text(
              '5. UPDATES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '5.1. PAYTON will use its best endeavors to ensure on-going development of the Software, including correction of errors and inexpediency and, at the discretion of PAYTON to change the Software with the aim of making the Software compatible with new versions of third party’s standard software.',
            ),
            SizedBox(height: 10),
            Text(
              '6. INFRINGEMENTS OF THIRD-PARTY RIGHTS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '6.1. PAYTON represents and warrants that it has the right to license the Software, including any documentation, to the Licensee, and that PAYTON holds the necessary rights, titles, and licenses to allow the Licensee to perform all rights contemplated by this Agreement, and that the Software does not infringe any third-party\'s right that is valid within and enforceable in Nigeria.',
            ),
            SizedBox(height: 10),
            Text(
              '6.2. The above representations and warranties do not apply to infringements or misappropriations resulting from modifications of the Software, including any documentation, by the Licensee, or the Licensee\'s operation or use of the Software with devices, data, or software furnished by the Licensee',
            ),
            SizedBox(height: 10),
            Text(
              '6.3. If the Licensee becomes aware of any infringement or potential infringement of the Software it shall promptly notify PAYTON in writing.',
            ),
            SizedBox(height: 10),
            Text(
              '7. LIABILITY OF THE LICENSEE',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '7.1. General rules of Contract laws are applicable to the Licensee’s breach of contract. In the event of the Licensee\'s breach of any of its obligations set out in this EULA, PAYTON shall be entitled to terminate this EULA with immediate effect.',
            ),
            SizedBox(height: 10),
            Text(
              '7.2. The Software delivered under this Agreement is a standard product, and the Licensee is aware that no software product is faultless in all situations and combinations.',
            ),
            SizedBox(height: 10),
            Text(
              '7.3. PAYTON shall not be liable for any defects. This Agreement includes neither warranty against defects, nor any warranty of fitness or suitability for a particular purpose.',
            ),
            SizedBox(height: 10),
            Text(
              '7.4. The actual scope and procedure for remedy of any errors or defects is at the free and independent discretion of PAYTON, who may remedy essential errors and defects by releasing an update of the Software PAYTON will remedy non-essential errors and defects to the extent PAYTON finds it necessary.',
            ),
            SizedBox(height: 10),
            Text(
              '8. LIMITATION OF LIABILITY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '8.1. PAYTON expressly disclaims any liability, whether expressed or implied with regard to (i) defects and errors, which are not related to the Software, but which are related to external factors, including other software products of the Licensee (iii) the interaction between the Software and any other hardware and/or software environment and organization at the Licensee’s location or at any remote location, including but not limited to hosting or data centers. (v) the Licensee’s changes and/or modifications in or with the Software, and (vi) compatibility between the Software and any new version, update etc. of third-party’s software.',
            ),
            SizedBox(height: 10),
            Text(
              '8.2. PAYTON shall not in any way be liable for circumstances related to the non-fulfilment of the Licensee’s duties in respect of this Agreement. In no event shall PAYTON be held liable for any damage resulting from loss of data.',
            ),
            SizedBox(height: 10),
            Text(
              '9. VALIDITY',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '9.1. If any provision in this Agreement is held to be illegal, invalid, or unenforceable, such provision(s) shall not affect the legality and validity of the other provisions in this agreement.',
            ),
            SizedBox(height: 10),
            Text(
              '10. GOVERNING LAW AND DISPUTE RESOLUTION',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '10.1. This EULA shall be governed and construed in accordance with the substantive Contractual Laws of Delta State, Nigeria, and supersedes all prior and contemporaneous oral or written agreement in relation to the subject matter.',
            ),
            SizedBox(height: 10),
            Text(
              '10.2. The Parties will use all reasonable efforts to solve any controversy that may arise from this EULA amicably through mediation. Disputes that cannot be settled shall be settled amicably at the court with competent jurisdiction within Delta state.',
            ),
          ],
        ),
      ),
    );
  }
}
