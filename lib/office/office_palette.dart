import 'dart:ui';

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'pixel_sprites.dart' show CharacterLook;

/// Every color used by `lib/office/**` lives here ("matcha green + coffee
/// brown" theme chosen by the project owner). Change a color here, not in the
/// widgets.
///
/// Character colors (skin/hair/shirt) are sprite art, kept here too.
class OfficePalette {
  OfficePalette._();

  // ── Raw theme colors ──
  static const darkGreen1 = Color(0xFF373D20);
  static const darkGreen2 = Color(0xFF424106);
  static const midGreen1 = Color(0xFF606C38);
  static const midGreen2 = Color(0xFF707C4F);
  static const matcha1 = Color(0xFFADC178);
  static const matcha2 = Color(0xFFA4B07E);
  static const creamYellow = Color(0xFFD4C88C);
  static const lightBrown1 = Color(0xFFC6A685);
  static const lightBrown2 = Color(0xFF8B5E34);
  static const coffee1 = Color(0xFF7F4F24);
  static const coffee2 = Color(0xFF6D4930);
  static const coffee3 = Color(0xFF582F0E);
  static const cream1 = Color(0xFFF6F6F1);
  static const cream2 = Color(0xFFEAE7E0);

  // ── Roles ──
  static const pageBackground = cream1;
  static const cardBackground = cream1;
  static const cardBorder = lightBrown1;
  static const textPrimary = coffee3;
  static const textSecondary = coffee2;
  static const sectionHeader = darkGreen1;

  // Office scene (the picture itself carries the room colors)
  static const sceneBackground = cream2;
  static const nameTagFill = cream1;
  static const nameTagText = coffee3;
  static const roomSignFill = cream1;
  static const roomSignText = darkGreen1;
  static const bubbleFill = cream1;
  static const briefTagText = coffee3;

  // Layout debug overlay (golden tests only)
  static const debugTap = Color(0xFFD81B60);
  static const debugClip = Color(0xFF1565C0);
  static const debugObstacle = Color(0x55D81B60);
  static const debugObstacleEdge = Color(0xFFD81B60);
  static const debugEdge = Color(0xFF00C853);
  static const debugSitEdge = Color(0xFFFFD600);
  static const debugNode = Color(0xFF00E5FF);
  static const debugText = Color(0xFFFFFFFF);
  static const debugTextBack = Color(0xCC000000);

  // Sample-data (mock) marking: warm cream + coffee, always with text.
  static const mockFill = creamYellow;
  static const mockBorder = coffee1;
  static const mockText = coffee3;

  /// Accent per department (room sign border). Quality is a lighter brown to
  /// tell it apart from management.
  static Color zone(StudioGroup g) => switch (g) {
        StudioGroup.frontOffice => creamYellow,
        StudioGroup.management => lightBrown1,
        StudioGroup.advisor => matcha1,
        StudioGroup.production => matcha2,
        StudioGroup.quality => Color.alphaBlend(const Color(0x40C6A685), cream2),
      };

  // ── Status colors ──
  // Normal states use theme greens/brown. Problem states stay red / orange /
  // grey on purpose so they never look like a normal state.
  static const statusUnknown = Color(0xFF9E9E9E);
  static const statusError = Color(0xFFC62828);
  static const statusTimeout = Color(0xFFEF6C00);
  static const statusCancelled = Color(0xFF616161);

  static Color agent(AgentStatus? s) => switch (s) {
        null => statusUnknown,
        AgentStatus.idle => lightBrown2,
        AgentStatus.thinking => midGreen2,
        AgentStatus.replied => darkGreen1,
        AgentStatus.error => statusError,
        AgentStatus.timeout => statusTimeout,
        AgentStatus.cancelled => statusCancelled,
      };

  /// Neutral grey for the "..." bubble of two agents standing together.
  static const Color chatBubble = Color(0xFF8A8478);

  /// Decorative flair (sleeping Z, coffee cup, steam) — never status colours.
  static const Color flairZ = Color(0xFF4A6FA5);
  static const Color flairCup = Color(0xFF7A4A2A);
  static const Color flairNote = Color(0xFFB0507A);
  static const Color flairSteam = Color(0xFFF6F2E8);

  static const Color verdictPass = darkGreen1;
  static const Color verdictFail = statusError;

  static Color task(TaskState s) => switch (s) {
        TaskState.queued => lightBrown2,
        TaskState.running => midGreen2,
        TaskState.done => darkGreen1,
        TaskState.error => statusError,
        TaskState.timeout => statusTimeout,
        TaskState.cancelled => statusCancelled,
      };

  static const failedText = statusError;

  static const legs = Color(0xFF4E4A3C);
  static const shoes = Color(0xFF2B2418);
  static const shadow = Color(0x55000000);
  static const screenGlow = Color(0xFFB2EBF2);
  static const spriteEye = Color(0xFF222222);
  static const spriteMouth = Color(0xFF6D3F2A);

  /// Look per roster key (`StudioAgentSpec.key`).
  static const Map<String, CharacterLook> characterLooks = {
  'serve': CharacterLook(hair: Color(0xFF5D4037), skin: Color(0xFFF1C27D), shirt: Color(0xFFE91E63), longHair: true),
  'pm': CharacterLook(hair: Color(0xFF263238), skin: Color(0xFFE0AC69), shirt: Color(0xFF3949AB)),
  'food': CharacterLook(hair: Color(0xFF8D6E63), skin: Color(0xFFFFDBAC), shirt: Color(0xFFFF7043), longHair: true),
  'travel': CharacterLook(hair: Color(0xFF4E342E), skin: Color(0xFFC68642), shirt: Color(0xFF26A69A)),
  'fortune': CharacterLook(hair: Color(0xFF6A1B9A), skin: Color(0xFFF1C27D), shirt: Color(0xFF7E57C2), longHair: true),
  'tcas': CharacterLook(hair: Color(0xFF212121), skin: Color(0xFFE0AC69), shirt: Color(0xFF1E88E5)),
  'dev': CharacterLook(hair: Color(0xFF37474F), skin: Color(0xFFFFDBAC), shirt: Color(0xFF546E7A)),
  'graphic': CharacterLook(hair: Color(0xFFE53935), skin: Color(0xFFF1C27D), shirt: Color(0xFFFDD835), longHair: true),
  'video': CharacterLook(hair: Color(0xFF111111), skin: Color(0xFF8D5524), shirt: Color(0xFF8E24AA)),
  'qa': CharacterLook(hair: Color(0xFF9E9E9E), skin: Color(0xFFE0AC69), shirt: Color(0xFF2E7D32)),
  };

  static const CharacterLook fallbackLook = CharacterLook(
  hair: Color(0xFF424242),
  skin: Color(0xFFE0AC69),
  shirt: Color(0xFF757575),
  );

}
