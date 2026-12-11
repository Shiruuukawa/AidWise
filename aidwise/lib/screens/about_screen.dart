import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../data/app_state.dart';
import '../data/app_version.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(title: appLabel(context, 'About')),
          SizedBox(height: context.u(16)),
        ],
        children: [
          Center(child: AidWiseLogo(size: 44)),
          SizedBox(height: context.u(12)),
          Center(child: Text('AidWise', style: AppText.heading(context, 30))),
          Center(
            child: Text(
              'Version $kAppVersion',
              style: AppText.body(context, 12),
            ),
          ),
          SizedBox(height: context.u(8)),
          Center(
            child: Text(
              appLabel(context, 'Know what to do. Be ready to help.'),
              style: AppText.body(context, 13),
            ),
          ),
          SizedBox(height: context.u(20)),
          Text(
            appLabel(context, 'First aid for student life'),
            style: AppText.heading(context, 18, w: FontWeight.w500),
          ),
          SizedBox(height: context.u(10)),
          Text(
            AppState.instance.tr(
              'AidWise is a student-centered first-aid application designed to provide accessible and easy-to-understand '
                  'information about common injuries within the school campus. It helps students identify injuries by body part, '
                  'recognize symptoms, follow step-by-step first-aid instructions, and understand safety precautions and warning '
                  'signs requiring medical attention.',
              'AidWise ay app para sa mga estudyante na nagbibigay ng madaling basahing impormasyon tungkol sa karaniwang pinsala sa school campus. Tinutulungan nito ang mga estudyante na hanapin ang pinsala ayon sa bahagi ng katawan, alamin ang mga sintomas, sundin ang first aid at malaman kung ano ang dapat iwasan at kung kailan kailangan ng doktor.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(16)),
          Text(
            AppState.instance.tr(
              'Currently, AidWise is developed primarily for use within the City College of Tagaytay (CCT), prioritizing '
                  'the safety and well-being of its students, faculty, and staff. It provides campus clinic information, '
                  'emergency contacts, and an AI-assisted guide, alongside basic first-aid information for common injuries and basic medical concerns.',
              'Sa ngayon, ginawa ang AidWise para sa City College of Tagaytay (CCT). Layunin nitong makatulong sa kaligtasan ng mga estudyante, guro at staff. May impormasyon tungkol sa school clinic, mga numerong tatawagan sa emergency, tulong mula sa chatbot at mga gabay sa first aid para sa karaniwang pinsala.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(16)),
          Text(
            AppState.instance.tr(
              'The application aims to promote first-aid awareness, emergency preparedness, and student safety by providing '
                  'practical information during unexpected situations. AidWise serves as an educational and informational tool and '
                  'is not intended to replace professional medical advice, diagnosis, or treatment.',
              'Layunin ng app na turuan ang mga estudyante tungkol sa first aid, paghahanda sa emergency at kaligtasan. Ang AidWise ay para sa pag-aaral at impormasyon. Hindi ito kapalit ng payo, pagsusuri o paggamot ng doktor.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(20)),
          InfoBox(
            title: appLabel(context, 'AI supports. It doesn’t diagnose.'),
            text: appLabel(
              context,
              'AI suggestions help you find or understand a guide. They can be inaccurate and must never replace professional advice.',
            ),
          ),
          SizedBox(height: context.u(14)),
          InfoBox(
            alert: true,
            title: appLabel(context, 'Medical disclaimer'),
            text: AppState.instance.tr(
              'For education and general guidance only. Not a substitute for medical diagnosis, treatment or certified '
                  'first-aid training. In an emergency, contact local emergency services.',
              'Para lamang sa pag-aaral at pangkalahatang gabay. Hindi ito kapalit ng pagsusuri, paggamot o tamang pagsasanay sa first aid. Kung may emergency, tumawag agad sa emergency services.',
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(title: appLabel(context, 'Privacy information')),
          SizedBox(height: context.u(18)),
        ],
        children: [
          Text(
            appLabel(context, 'How your information is used'),
            style: AppText.heading(context, 22, height: 1.25),
          ),
          SizedBox(height: context.u(14)),
          Text(
            AppState.instance.tr(
              'AidWise does not ask you to create an account. Your saved guides, first aid kit selections and up to 50 chat conversations are stored in local app preferences (not separately encrypted) and can be '
                  'removed at any time from Settings > Clear Data.',
              'Hindi kailangan ng account sa AidWise. Ang mga naka-save na gabay, napiling gamit sa first aid kit at hanggang 50 chat ay nasa device mo. Wala silang hiwalay na encryption. Puwede mo silang burahin sa Settings > Clear Data.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(14)),
          Text(
            AppState.instance.tr(
              'Mr. P. Wise matches your typed questions, conversation history and quoted replies to the first-aid guides stored on your device. It does not send typed chats or selected first aid supplies to an AI provider. Device speech recognition may use an online recognition service, depending on your phone. '
                  'Please do not include your name, ID number, or other personal details in your questions.',
              'Iniuugnay ni Mr. P. Wise ang mga tanong, kasaysayan ng chat at mensaheng nireplyan mo sa mga gabay na nasa device mo. Hindi ipinapadala ang mga tinype mong chat o napiling first aid supplies sa AI provider. Ang pagkilala sa boses ay posibleng gumamit ng internet depende sa phone mo. Huwag isama ang pangalan, ID number o ibang personal na impormasyon sa iyong mga tanong.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(14)),
          Text(
            AppState.instance.tr(
              'When you check for updates, AidWise contacts GitHub to retrieve public release information. If you approve an update, the APK is downloaded to temporary app storage and verified before Android opens the installer. Your chats and saved guides are not included in these requests.',
              'Kapag nag-check ka ng update, kumokonekta ang AidWise sa GitHub para kunin ang public release information. Kapag inaprubahan mo ang update, dina-download at vine-verify ang APK sa pansamantalang storage bago buksan ang Android installer. Hindi kasama sa mga request na ito ang chats at saved guides mo.',
            ),
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(20)),
          InfoBox(
            title: appLabel(context, 'Your choice'),
            text: appLabel(
              context,
              'You can delete your saved guides, kit selections and AI chat history on this device whenever you want.',
            ),
          ),
        ],
      ),
    );
  }
}
