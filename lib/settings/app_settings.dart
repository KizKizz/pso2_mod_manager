import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pso2_mod_manager/app_localization/app_locale.dart';
import 'package:pso2_mod_manager/app_localization/app_text.dart';
import 'package:pso2_mod_manager/app_localization/item_locale.dart';
import 'package:pso2_mod_manager/app_pages_index.dart';
import 'package:pso2_mod_manager/global_vars.dart';
import 'package:pso2_mod_manager/settings/profile_reload_popup.dart';
import 'package:pso2_mod_manager/settings/repath_confirm_popup.dart';
import 'package:pso2_mod_manager/shared_prefs.dart';
import 'package:pso2_mod_manager/v3_home/homepage.dart';
import 'package:pso2_mod_manager/v3_home/settings.dart';
import 'package:pso2_mod_manager/v3_widgets/animated_hori_toggle_layout.dart';
import 'package:pso2_mod_manager/v3_widgets/horizintal_divider.dart';
import 'package:pso2_mod_manager/v3_widgets/info_box.dart';
import 'package:pso2_mod_manager/v3_widgets/item_icons_refresh_popup.dart';
import 'package:pso2_mod_manager/v3_widgets/popup_dismissed_delay_popup.dart';
import 'package:pso2_mod_manager/v3_widgets/tooltip.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signals/signals_flutter.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class AppSettingsLayout extends SignalStatefulWidget {
  const AppSettingsLayout({super.key});

  @override
  State<AppSettingsLayout> createState() => _AppSettingsLayoutState();
}

class _AppSettingsLayoutState extends State<AppSettingsLayout> {
  late List<AppLocale> appLocales;
  bool reloadButtonVisible = false;
  int currentSelectedProfile = modManCurActiveProfile;

  @override
  void initState() {
    // Load app locales
    appLocales = AppLocale().loadLocales();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Refresh
    if (settingChangeStatus.value != settingChangeStatus.peek()) {
      setState(() {});
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        double buttonWidth = scrollbarsAlwaysVisible.value ? constraints.maxWidth - 15 : constraints.maxWidth;
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              mouseCursor: MouseCursor.defer,
              onLongPress: () async {
                final delayValue = await popupDismissedDelayPopup(context);
                if (delayValue != null) {
                  popupAfterDismissWaitDelayMilli = delayValue;
                  final prefs = await SharedPreferences.getInstance();
                  prefs.setInt('popupAfterDismissWaitDelayMilli', popupAfterDismissWaitDelayMilli);
                }
              },
              child: Text(appText.appSettings, style: Theme.of(context).textTheme.titleLarge),
            ),
            const HoriDivider(),
            Expanded(
              child: ScrollbarTheme(
                data: ScrollbarThemeData(trackVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value), thumbVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value)),
                child: SingleChildScrollView(
                  physics: const SuperRangeMaintainingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(right: scrollbarsAlwaysVisible.value ? 15 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        // Player Item Database
                        SettingsHeader(icon: Icons.dataset_outlined, text: appText.playerItemDatabase),
                        Padding(
                          padding: const EdgeInsets.only(left: 15),
                          child: Text(
                            appText.dText(appText.latestVersionNumber, '${remotePlayerDataVersion.$1} - ${remotePlayerDataVersion.$2.split(': ').last}'),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 15),
                          child: Text(appText.dText(appText.localVersionNumber, localPlayerDataVersion.toString()), style: Theme.of(context).textTheme.bodyMedium),
                        ),
                        // Profile
                        SettingsHeader(icon: modManCurActiveProfile == 1 ? Icons.filter_1 : Icons.filter_2, text: appText.profiles),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.profile1, appText.profile2],
                          initialIndex: modManCurActiveProfile == 1 ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? modManCurActiveProfile = 1 : modManCurActiveProfile = 2;
                            prefs.setInt('modManCurActiveProfile', modManCurActiveProfile);
                            pso2binDirPath = modManCurActiveProfile == 1 ? prefs.getString('pso2binDirPath') ?? '' : prefs.getString('pso2binDirPath_profile2') ?? '';
                            if (currentSelectedProfile != modManCurActiveProfile) {
                              currentSelectedProfile = modManCurActiveProfile;
                              // ignore: use_build_context_synchronously
                              await profileReloadPopup(context);
                            }
                            // reloadButtonVisible = true;
                            setState(() {});
                          },
                        ),
                        // Visibility(
                        //   visible: reloadButtonVisible,
                        //   child: SizedBox(
                        //     width: double.infinity,
                        //     child: OutlinedButton(
                        //       onPressed: () async {
                        //         reloadButtonVisible = false;
                        //         // pso2RegionVersion.value = await pso2RegionCheck();
                        //         pageIndex = 6;
                        //         modListReload = true;
                        //         curPage.value = appPages[pageIndex];
                        //       },
                        //       child: Text(appText.reload),
                        //     ),
                        //   ),
                        // ),
                        // Language
                        SettingsHeader(icon: Icons.language, text: appText.uiLanguage),
                        AnimatedHorizontalToggleLayout(
                          taps: appLocales.map((e) => e.language).toList(),
                          initialIndex: appLocales.indexWhere((e) => e.isActive),
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            for (var e in appLocales) {
                              e.isActive = false;
                            }
                            appLocales[targetIndex].isActive = true;
                            appLocales[targetIndex].saveSettings(appLocales);
                            appText = AppText.fromJson(jsonDecode(File(appLocales[targetIndex].translationFilePath).readAsStringSync()));
                            final prefs = await SharedPreferences.getInstance();
                            activeUILanguage = appLocales[targetIndex].language;
                            prefs.setString('activeUILanguage', activeUILanguage);
                            settingChangeStatus.value = 'Changed UI langage to ${appLocales[targetIndex].language}';
                          },
                        ),
                        // Item name language
                        SettingsHeader(icon: Icons.language, text: appText.itemNameLanguage),
                        AnimatedHorizontalToggleLayout(
                          taps: const ['EN', 'JP'],
                          initialIndex: itemNameLanguage == ItemNameLanguage.en ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? itemNameLanguage = ItemNameLanguage.en : itemNameLanguage = ItemNameLanguage.jp;
                            prefs.setString('itemNameLanguage', itemNameLanguage.value);
                          },
                        ),
                        // v2 Homepage
                        SettingsHeader(icon: Icons.view_sidebar, text: appText.homepageStyle),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.legacy, appText.xnew],
                          initialIndex: v2Homepage.value ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? v2Homepage.value = true : v2Homepage.value = false;
                            prefs.setBool('v2Homepage', v2Homepage.value);
                          },
                        ),
                        // v2 Homepage Applied list hide
                        Visibility(
                          visible: v2Homepage.value,
                          child: SettingsHeader(icon: Icons.highlight_alt_outlined, text: appText.hideAppliedList),
                        ),
                        Visibility(
                          visible: v2Homepage.value,
                          child: AnimatedHorizontalToggleLayout(
                            taps: [appText.show, appText.hide],
                            initialIndex: showAppliedListV2.value ? 0 : 1,
                            width: buttonWidth,
                            onChange: (currentIndex, targetIndex) async {
                              final prefs = await SharedPreferences.getInstance();
                              targetIndex == 0 ? showAppliedListV2.value = true : showAppliedListV2.value = false;
                              prefs.setBool('showAppliedListV2', showAppliedListV2.value);
                            },
                          ),
                        ),
                        // Default Homepage
                        SettingsHeader(icon: Icons.home, text: appText.defaultHomepage),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.itemList, appText.modList, appText.modSets],
                          initialIndex: defaultHomepageIndex,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            defaultHomepageIndex = targetIndex;
                            prefs.setInt('defaultHomepageIndex', defaultHomepageIndex);
                          },
                        ),
                        // Side menu
                        SettingsHeader(icon: Icons.view_sidebar, text: appText.sideBar),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.minimal, appText.alwaysExpanded],
                          initialIndex: sideMenuAlwaysExpanded ? 1 : 0,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 1 ? sideMenuAlwaysExpanded = true : sideMenuAlwaysExpanded = false;
                            sideMenuAlwaysExpanded ? sideBarCollapse.value = false : sideBarCollapse.value = true;
                            prefs.setBool('sideMenuAlwaysExpanded', sideMenuAlwaysExpanded);
                          },
                        ),
                        // Item icon slides
                        SettingsHeader(icon: Icons.slow_motion_video, text: appText.itemIconSlides),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.on, appText.off],
                          initialIndex: itemIconSlides.value ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? itemIconSlides.value = true : itemIconSlides.value = false;
                            prefs.setBool('itemIconSlides', itemIconSlides.value);
                          },
                        ),

                        // Scrollbars always visible
                        SettingsHeader(icon: Icons.swipe_up_sharp, text: appText.scrollbarsAlwaysVisible),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.on, appText.off],
                          initialIndex: scrollbarsAlwaysVisible.value ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? scrollbarsAlwaysVisible.value = true : scrollbarsAlwaysVisible.value = false;
                            prefs.setBool('scrollbarsAlwaysVisible', scrollbarsAlwaysVisible.value);
                            settingChangeStatus.value = 'scrollbar visible ${scrollbarsAlwaysVisible.value}';
                          },
                        ),
                        // Use alt file picker
                        SettingsHeader(icon: Icons.file_open, text: appText.useAlternateFilePicker),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.on, appText.off],
                          initialIndex: useAltFilePicker ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? useAltFilePicker = true : useAltFilePicker = false;
                            prefs.setBool('useAltFilePicker', useAltFilePicker);
                          },
                        ),
                        // Hide empty cate
                        SettingsHeader(icon: Icons.hide_source, text: appText.hideEmptyCategories),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.on, appText.off],
                          initialIndex: hideEmptyCategories ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? hideEmptyCategories = true : hideEmptyCategories = false;
                            prefs.setBool('hideEmptyCategories', hideEmptyCategories);
                          },
                        ),
                        // Screensaver
                        SettingsHeader(icon: Icons.photo_size_select_large_rounded, text: appText.hideUIWhenAppUnfocused),
                        AnimatedHorizontalToggleLayout(
                          taps: [appText.on, appText.off],
                          initialIndex: hideUIWhenAppUnfocused ? 0 : 1,
                          width: buttonWidth,
                          onChange: (currentIndex, targetIndex) async {
                            final prefs = await SharedPreferences.getInstance();
                            targetIndex == 0 ? hideUIWhenAppUnfocused = true : hideUIWhenAppUnfocused = false;
                            prefs.setBool('hideUIWhenAppUnfocused', hideUIWhenAppUnfocused);
                          },
                        ),
                        Row(
                          spacing: 2.5,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: 5),
                            Text(appText.startAfter, style: Theme.of(context).textTheme.labelMedium),
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(overlayShape: SliderComponentShape.noOverlay, showValueIndicator: ShowValueIndicator.onDrag),
                                child: Slider(
                                  value: hideUIInitDelaySeconds.toDouble(),
                                  min: 0,
                                  max: 250,
                                  label: appText.dText(appText.intervalNumSecond, hideUIInitDelaySeconds.toString()),
                                  onChanged: (value) async {
                                    final prefs = await SharedPreferences.getInstance();
                                    hideUIInitDelaySeconds = value.toInt();
                                    prefs.setInt('hideUIInitDelaySeconds', hideUIInitDelaySeconds);
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                            InfoBox(info: appText.dText(appText.intervalNumSecond, hideUIInitDelaySeconds.toString()), borderHighlight: false),
                          ],
                        ),
                        // Item Icons Refresh
                        SettingsHeader(icon: Icons.replay_circle_filled_sharp, text: appText.refreshItemIcon),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () async {
                              await itemIconsRefreshPopup();
                            },
                            child: Text(appText.refresh),
                          ),
                        ),
                        // Main paths reselect
                        SettingsHeader(icon: Icons.folder, text: appText.mainPaths),
                        Column(
                          spacing: 5,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ModManTooltip(
                              message: appText.dText(appText.currentPathFolder, pso2binDirPath),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final result = await repathConfirmPopup(context, true, pso2binDirPath);
                                    if (result) {
                                      final prefs = await SharedPreferences.getInstance();
                                      prefs.setString('pso2binPreviousPath', pso2binDirPath);
                                      pso2binDirPath = '';
                                      modManCurActiveProfile == 1 ? prefs.setString('pso2binDirPath', pso2binDirPath) : prefs.setString('pso2binDirPath_profile2', pso2binDirPath);
                                      pageIndex = 6;
                                      curPage.value = appPages[pageIndex];
                                    }
                                  },
                                  child: Text(appText.selectPso2BinFolder),
                                ),
                              ),
                            ),
                            ModManTooltip(
                              message: appText.dText(appText.currentPathFolder, mainDataDirPath),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final result = await repathConfirmPopup(context, false, mainDataDirPath);
                                    if (result) {
                                      final prefs = await SharedPreferences.getInstance();
                                      prefs.setString('mainDirPreviousPath', mainDataDirPath);
                                      mainDataDirPath = '';
                                      prefs.setString('mainDataDirPath', mainDataDirPath);
                                      pageIndex = 6;
                                      curPage.value = appPages[pageIndex];
                                    }
                                  },
                                  child: Text(appText.selectModManagerDataFolder),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Main paths reselect fix
                        SettingsHeader(icon: Icons.folder, text: appText.pathFix),
                        Column(
                          spacing: 5,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ModManTooltip(
                              message: appText.dText(appText.currentPathFolder, pso2binDirPath),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final result = await repathConfirmPopup(context, true, pso2binDirPath);
                                    if (result) {
                                      final prefs = await SharedPreferences.getInstance();
                                      prefs.setString('pso2binPreviousPath', pso2binDirPath);
                                      pso2binDirPath = '';
                                      modManCurActiveProfile == 1 ? prefs.setString('pso2binDirPath', pso2binDirPath) : prefs.setString('pso2binDirPath_profile2', pso2binDirPath);
                                      pageIndex = 6;
                                      curPage.value = appPages[pageIndex];
                                    }
                                  },
                                  child: Text(appText.selectPso2BinFolder),
                                ),
                              ),
                            ),
                            ModManTooltip(
                              message: appText.dText(appText.currentPathFolder, mainDataDirPath),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final result = await repathConfirmPopup(context, false, mainDataDirPath);
                                    if (result) {
                                      final prefs = await SharedPreferences.getInstance();
                                      prefs.setString('mainDirPreviousPath', mainDataDirPath);
                                      mainDataDirPath = '';
                                      prefs.setString('mainDataDirPath', mainDataDirPath);
                                      pageIndex = 6;
                                      curPage.value = appPages[pageIndex];
                                    }
                                  },
                                  child: Text(appText.selectModManagerDataFolder),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
