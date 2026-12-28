import 'package:flutter/widgets.dart';

/// The icons of the app after sign-in: one family, one stroke, one grid.
///
/// Phosphor 2.1 (MIT, see assets/fonts/Phosphor-LICENSE.txt), bundled so that
/// it looks the same on every device. The fill variant marks what is chosen or
/// live. The release build keeps only the glyphs that are used.
///
/// To add one: look its code up in `src/regular/style.css` of the npm package
/// `@phosphor-icons/web`. The code of the fill variant is the same.
abstract final class AppIcons {
  static const _regular = 'Phosphor';
  static const _fill = 'PhosphorFill';

  static const androidLogoFill = IconData(0xe008, fontFamily: _fill);
  static const arrowCounterClockwise = IconData(0xe038, fontFamily: _regular);
  static const arrowDown = IconData(0xe03e, fontFamily: _regular);
  static const arrowDownRight = IconData(0xe042, fontFamily: _regular);
  static const arrowLeft = IconData(0xe058, fontFamily: _regular);
  static const arrowRight = IconData(0xe06c, fontFamily: _regular);
  static const arrowSquareOut = IconData(0xe5de, fontFamily: _regular);
  static const arrowUp = IconData(0xe08e, fontFamily: _regular);
  static const arrowUpRight = IconData(0xe092, fontFamily: _regular);
  static const arrowsDownUp = IconData(0xe098, fontFamily: _regular);
  static const atom = IconData(0xe5e4, fontFamily: _regular);
  static const barcode = IconData(0xe0b8, fontFamily: _regular);
  static const bell = IconData(0xe0ce, fontFamily: _regular);
  static const bellFill = IconData(0xe0ce, fontFamily: _fill);
  static const bellRinging = IconData(0xe5e8, fontFamily: _regular);
  static const broom = IconData(0xec54, fontFamily: _regular);
  static const bugBeetle = IconData(0xe5f6, fontFamily: _regular);
  static const bus = IconData(0xe106, fontFamily: _regular);
  static const calendarBlank = IconData(0xe10a, fontFamily: _regular);
  static const calendarCheck = IconData(0xe712, fontFamily: _regular);
  static const cameraFill = IconData(0xe10e, fontFamily: _fill);
  static const carFill = IconData(0xe112, fontFamily: _fill);
  static const carProfile = IconData(0xe8cc, fontFamily: _regular);
  static const carProfileFill = IconData(0xe8cc, fontFamily: _fill);
  static const caretDoubleLeft = IconData(0xe128, fontFamily: _regular);
  static const caretDoubleRight = IconData(0xe12a, fontFamily: _regular);
  static const caretDown = IconData(0xe136, fontFamily: _regular);
  static const caretLeft = IconData(0xe138, fontFamily: _regular);
  static const caretRight = IconData(0xe13a, fontFamily: _regular);
  static const caretUp = IconData(0xe13c, fontFamily: _regular);
  static const chartBar = IconData(0xe150, fontFamily: _regular);
  static const chartBarFill = IconData(0xe150, fontFamily: _fill);
  static const chartLineUp = IconData(0xe156, fontFamily: _regular);
  static const chartLineUpFill = IconData(0xe156, fontFamily: _fill);
  static const chartScatter = IconData(0xeaac, fontFamily: _regular);
  static const chatCircleDots = IconData(0xe16c, fontFamily: _regular);
  static const check = IconData(0xe182, fontFamily: _regular);
  static const checkCircle = IconData(0xe184, fontFamily: _regular);
  static const checkCircleFill = IconData(0xe184, fontFamily: _fill);
  static const circle = IconData(0xe18a, fontFamily: _regular);
  static const circleHalf = IconData(0xe18c, fontFamily: _regular);
  static const clock = IconData(0xe19a, fontFamily: _regular);
  static const clockFill = IconData(0xe19a, fontFamily: _fill);
  static const clockCounterClockwise = IconData(0xe1a0, fontFamily: _regular);
  static const clockCounterClockwiseFill = IconData(0xe1a0, fontFamily: _fill);
  static const clockUser = IconData(0xedec, fontFamily: _regular);
  static const cloud = IconData(0xe1aa, fontFamily: _regular);
  static const cloudFill = IconData(0xe1aa, fontFamily: _fill);
  static const cloudArrowUp = IconData(0xe1ae, fontFamily: _regular);
  static const cloudSlash = IconData(0xe1b6, fontFamily: _regular);
  static const copy = IconData(0xe1ca, fontFamily: _regular);
  static const crosshairSimple = IconData(0xe1d8, fontFamily: _regular);
  static const crosshairSimpleFill = IconData(0xe1d8, fontFamily: _fill);
  static const deviceMobile = IconData(0xe1e0, fontFamily: _regular);
  static const devices = IconData(0xeba4, fontFamily: _regular);
  static const dotsSixVertical = IconData(0xeae2, fontFamily: _regular);
  static const dotsThreeVertical = IconData(0xe208, fontFamily: _regular);
  static const downloadSimple = IconData(0xe20c, fontFamily: _regular);
  static const dropHalfFill = IconData(0xe566, fontFamily: _fill);
  static const envelopeSimpleOpen = IconData(0xe21a, fontFamily: _regular);
  static const eye = IconData(0xe220, fontFamily: _regular);
  static const eyeSlash = IconData(0xe224, fontFamily: _regular);
  static const factory = IconData(0xe760, fontFamily: _regular);
  static const fileArrowUp = IconData(0xe61e, fontFamily: _regular);
  static const filePdf = IconData(0xe702, fontFamily: _regular);
  static const fingerprint = IconData(0xe23e, fontFamily: _regular);
  static const flagCheckered = IconData(0xea38, fontFamily: _regular);
  static const flagCheckeredFill = IconData(0xea38, fontFamily: _fill);
  static const flameFill = IconData(0xe624, fontFamily: _fill);
  static const flask = IconData(0xe79e, fontFamily: _regular);
  static const gasPump = IconData(0xe768, fontFamily: _regular);
  static const gasPumpFill = IconData(0xe768, fontFamily: _fill);
  static const gauge = IconData(0xe628, fontFamily: _regular);
  static const gaugeFill = IconData(0xe628, fontFamily: _fill);
  static const gearSix = IconData(0xe272, fontFamily: _regular);
  static const gearSixFill = IconData(0xe272, fontFamily: _fill);
  static const gitBranch = IconData(0xe278, fontFamily: _regular);
  static const globeHemisphereEast = IconData(0xe28a, fontFamily: _regular);
  static const gpsFix = IconData(0xedd6, fontFamily: _regular);
  static const gpsFixFill = IconData(0xedd6, fontFamily: _fill);
  static const hourglassMedium = IconData(0xe2b8, fontFamily: _regular);
  static const house = IconData(0xe2c2, fontFamily: _regular);
  static const houseFill = IconData(0xe2c2, fontFamily: _fill);
  static const image = IconData(0xe2ca, fontFamily: _regular);
  static const imageSquare = IconData(0xe2cc, fontFamily: _regular);
  static const info = IconData(0xe2ce, fontFamily: _regular);
  static const infoFill = IconData(0xe2ce, fontFamily: _fill);
  static const key = IconData(0xe2d6, fontFamily: _regular);
  static const leaf = IconData(0xe2da, fontFamily: _regular);
  static const leafFill = IconData(0xe2da, fontFamily: _fill);
  static const lightbulb = IconData(0xe2dc, fontFamily: _regular);
  static const lightbulbFilament = IconData(0xe63c, fontFamily: _regular);
  static const lightning = IconData(0xe2de, fontFamily: _regular);
  static const lightningFill = IconData(0xe2de, fontFamily: _fill);
  static const lockKey = IconData(0xe2fe, fontFamily: _regular);
  static const magnifyingGlass = IconData(0xe30c, fontFamily: _regular);
  static const mapPin = IconData(0xe316, fontFamily: _regular);
  static const mapPinFill = IconData(0xe316, fontFamily: _fill);
  static const mapTrifold = IconData(0xe31a, fontFamily: _regular);
  static const mapTrifoldFill = IconData(0xe31a, fontFamily: _fill);
  static const medalFill = IconData(0xe320, fontFamily: _fill);
  static const minus = IconData(0xe32a, fontFamily: _regular);
  static const moon = IconData(0xe330, fontFamily: _regular);
  static const mopedFill = IconData(0xe824, fontFamily: _fill);
  static const motorcycle = IconData(0xe80a, fontFamily: _regular);
  static const motorcycleFill = IconData(0xe80a, fontFamily: _fill);
  static const navigationArrow = IconData(0xeade, fontFamily: _regular);
  static const navigationArrowFill = IconData(0xeade, fontFamily: _fill);
  static const path = IconData(0xe39c, fontFamily: _regular);
  static const pauseFill = IconData(0xe39e, fontFamily: _fill);
  static const pencilSimple = IconData(0xe3b4, fontFamily: _regular);
  static const playFill = IconData(0xe3d0, fontFamily: _fill);
  static const plus = IconData(0xe3d4, fontFamily: _regular);
  static const plusFill = IconData(0xe3d4, fontFamily: _fill);
  static const pulse = IconData(0xe000, fontFamily: _regular);
  static const question = IconData(0xe3e8, fontFamily: _regular);
  static const questionFill = IconData(0xe3e8, fontFamily: _fill);
  static const radioButtonFill = IconData(0xeb08, fontFamily: _fill);
  static const roadHorizon = IconData(0xe838, fontFamily: _regular);
  static const ruler = IconData(0xe6b8, fontFamily: _regular);
  static const scooter = IconData(0xe820, fontFamily: _regular);
  static const shieldCheck = IconData(0xe40c, fontFamily: _regular);
  static const shieldCheckFill = IconData(0xe40c, fontFamily: _fill);
  static const shieldStar = IconData(0xec34, fontFamily: _regular);
  static const signIn = IconData(0xe428, fontFamily: _regular);
  static const signOut = IconData(0xe42a, fontFamily: _regular);
  static const slidersHorizontal = IconData(0xe434, fontFamily: _regular);
  static const speedometer = IconData(0xee74, fontFamily: _regular);
  static const speedometerFill = IconData(0xee74, fontFamily: _fill);
  static const squaresFour = IconData(0xe464, fontFamily: _regular);
  static const squaresFourFill = IconData(0xe464, fontFamily: _fill);
  static const steeringWheel = IconData(0xe9ac, fontFamily: _regular);
  static const steeringWheelFill = IconData(0xe9ac, fontFamily: _fill);
  static const stopFill = IconData(0xe46c, fontFamily: _fill);
  static const sun = IconData(0xe472, fontFamily: _regular);
  static const target = IconData(0xe47c, fontFamily: _regular);
  static const targetFill = IconData(0xe47c, fontFamily: _fill);
  static const timer = IconData(0xe492, fontFamily: _regular);
  static const timerFill = IconData(0xe492, fontFamily: _fill);
  static const trainFill = IconData(0xe496, fontFamily: _fill);
  static const trash = IconData(0xe4a6, fontFamily: _regular);
  static const trendDown = IconData(0xe4ac, fontFamily: _regular);
  static const trendUp = IconData(0xe4ae, fontFamily: _regular);
  static const trophy = IconData(0xe67e, fontFamily: _regular);
  static const trophyFill = IconData(0xe67e, fontFamily: _fill);
  static const userFill = IconData(0xe4c2, fontFamily: _fill);
  static const userCircle = IconData(0xe4c4, fontFamily: _regular);
  static const userCircleFill = IconData(0xe4c4, fontFamily: _fill);
  static const userGear = IconData(0xe4cc, fontFamily: _regular);
  static const userMinus = IconData(0xe4ce, fontFamily: _regular);
  static const userPlus = IconData(0xe4d0, fontFamily: _regular);
  static const usersThree = IconData(0xe68e, fontFamily: _regular);
  static const usersThreeFill = IconData(0xe68e, fontFamily: _fill);
  static const warning = IconData(0xe4e0, fontFamily: _regular);
  static const warningFill = IconData(0xe4e0, fontFamily: _fill);
  static const warningCircleFill = IconData(0xe4e2, fontFamily: _fill);
  static const waveSine = IconData(0xea9a, fontFamily: _regular);
  static const wind = IconData(0xe5d2, fontFamily: _regular);
  static const wrench = IconData(0xe5d4, fontFamily: _regular);
  static const x = IconData(0xe4f6, fontFamily: _regular);
}

/// The two layers of a duotone icon: a soft body under a crisp outline.
@immutable
class DuotoneIconData {
  const DuotoneIconData(this.body, this.outline);

  final IconData body;
  final IconData outline;
}

abstract final class AppDuotone {
  static const _family = 'PhosphorDuotone';

  static const atom = DuotoneIconData(
    IconData(0xe5e4, fontFamily: _family),
    IconData(0xe5e5, fontFamily: _family),
  );
  static const bell = DuotoneIconData(
    IconData(0xe0ce, fontFamily: _family),
    IconData(0xe0cf, fontFamily: _family),
  );
  static const bellRinging = DuotoneIconData(
    IconData(0xe5e8, fontFamily: _family),
    IconData(0xe5e9, fontFamily: _family),
  );
  static const brain = DuotoneIconData(
    IconData(0xe74e, fontFamily: _family),
    IconData(0xe74f, fontFamily: _family),
  );
  static const bugBeetle = DuotoneIconData(
    IconData(0xe5f6, fontFamily: _family),
    IconData(0xe5f7, fontFamily: _family),
  );
  static const calendarBlank = DuotoneIconData(
    IconData(0xe10a, fontFamily: _family),
    IconData(0xe10b, fontFamily: _family),
  );
  static const carProfile = DuotoneIconData(
    IconData(0xe8cc, fontFamily: _family),
    IconData(0xe8cd, fontFamily: _family),
  );
  static const chartBar = DuotoneIconData(
    IconData(0xe150, fontFamily: _family),
    IconData(0xe151, fontFamily: _family),
  );
  static const chartLineUp = DuotoneIconData(
    IconData(0xe156, fontFamily: _family),
    IconData(0xe157, fontFamily: _family),
  );
  static const chatCircleDots = DuotoneIconData(
    IconData(0xe16c, fontFamily: _family),
    IconData(0xe16d, fontFamily: _family),
  );
  static const checkCircle = DuotoneIconData(
    IconData(0xe184, fontFamily: _family),
    IconData(0xe185, fontFamily: _family),
  );
  static const clipboardText = DuotoneIconData(
    IconData(0xe198, fontFamily: _family),
    IconData(0xe199, fontFamily: _family),
  );
  static const clock = DuotoneIconData(
    IconData(0xe19a, fontFamily: _family),
    IconData(0xe19b, fontFamily: _family),
  );
  static const clockCounterClockwise = DuotoneIconData(
    IconData(0xe1a0, fontFamily: _family),
    IconData(0xe1a1, fontFamily: _family),
  );
  static const cloud = DuotoneIconData(
    IconData(0xe1aa, fontFamily: _family),
    IconData(0xe1ab, fontFamily: _family),
  );
  static const crown = DuotoneIconData(
    IconData(0xe614, fontFamily: _family),
    IconData(0xe615, fontFamily: _family),
  );
  static const database = DuotoneIconData(
    IconData(0xe1de, fontFamily: _family),
    IconData(0xe1df, fontFamily: _family),
  );
  static const dropHalf = DuotoneIconData(
    IconData(0xe566, fontFamily: _family),
    IconData(0xe567, fontFamily: _family),
  );
  static const factory = DuotoneIconData(
    IconData(0xe760, fontFamily: _family),
    IconData(0xe761, fontFamily: _family),
  );
  static const files = DuotoneIconData(
    IconData(0xe710, fontFamily: _family),
    IconData(0xe711, fontFamily: _family),
  );
  static const flask = DuotoneIconData(
    IconData(0xe79e, fontFamily: _family),
    IconData(0xe79f, fontFamily: _family),
  );
  static const gasPump = DuotoneIconData(
    IconData(0xe768, fontFamily: _family),
    IconData(0xe769, fontFamily: _family),
  );
  static const gauge = DuotoneIconData(
    IconData(0xe628, fontFamily: _family),
    IconData(0xe629, fontFamily: _family),
  );
  static const gearSix = DuotoneIconData(
    IconData(0xe272, fontFamily: _family),
    IconData(0xe273, fontFamily: _family),
  );
  static const hardDrives = DuotoneIconData(
    IconData(0xe2a0, fontFamily: _family),
    IconData(0xe2a1, fontFamily: _family),
  );
  static const hourglassMedium = DuotoneIconData(
    IconData(0xe2b8, fontFamily: _family),
    IconData(0xe2b9, fontFamily: _family),
  );
  static const key = DuotoneIconData(
    IconData(0xe2d6, fontFamily: _family),
    IconData(0xe2d7, fontFamily: _family),
  );
  static const leaf = DuotoneIconData(
    IconData(0xe2da, fontFamily: _family),
    IconData(0xe2db, fontFamily: _family),
  );
  static const lightbulbFilament = DuotoneIconData(
    IconData(0xe63c, fontFamily: _family),
    IconData(0xe63d, fontFamily: _family),
  );
  static const lightning = DuotoneIconData(
    IconData(0xe2de, fontFamily: _family),
    IconData(0xe2df, fontFamily: _family),
  );
  static const listChecks = DuotoneIconData(
    IconData(0xeadc, fontFamily: _family),
    IconData(0xeadd, fontFamily: _family),
  );
  static const mapPinLine = DuotoneIconData(
    IconData(0xe318, fontFamily: _family),
    IconData(0xe319, fontFamily: _family),
  );
  static const mapTrifold = DuotoneIconData(
    IconData(0xe31a, fontFamily: _family),
    IconData(0xe31b, fontFamily: _family),
  );
  static const motorcycle = DuotoneIconData(
    IconData(0xe80a, fontFamily: _family),
    IconData(0xe80b, fontFamily: _family),
  );
  static const path = DuotoneIconData(
    IconData(0xe39c, fontFamily: _family),
    IconData(0xe39d, fontFamily: _family),
  );
  static const pulse = DuotoneIconData(
    IconData(0xe000, fontFamily: _family),
    IconData(0xe001, fontFamily: _family),
  );
  static const roadHorizon = DuotoneIconData(
    IconData(0xe838, fontFamily: _family),
    IconData(0xe839, fontFamily: _family),
  );
  static const shieldCheck = DuotoneIconData(
    IconData(0xe40c, fontFamily: _family),
    IconData(0xe40f, fontFamily: _family),
  );
  static const slidersHorizontal = DuotoneIconData(
    IconData(0xe434, fontFamily: _family),
    IconData(0xe435, fontFamily: _family),
  );
  static const sparkle = DuotoneIconData(
    IconData(0xe6a2, fontFamily: _family),
    IconData(0xe6a3, fontFamily: _family),
  );
  static const speedometer = DuotoneIconData(
    IconData(0xee74, fontFamily: _family),
    IconData(0xee75, fontFamily: _family),
  );
  static const steeringWheel = DuotoneIconData(
    IconData(0xe9ac, fontFamily: _family),
    IconData(0xe9ad, fontFamily: _family),
  );
  static const target = DuotoneIconData(
    IconData(0xe47c, fontFamily: _family),
    IconData(0xe47d, fontFamily: _family),
  );
  static const tray = DuotoneIconData(
    IconData(0xe4aa, fontFamily: _family),
    IconData(0xe4ab, fontFamily: _family),
  );
  static const trophy = DuotoneIconData(
    IconData(0xe67e, fontFamily: _family),
    IconData(0xe67f, fontFamily: _family),
  );
  static const uploadSimple = DuotoneIconData(
    IconData(0xe4c0, fontFamily: _family),
    IconData(0xe4c1, fontFamily: _family),
  );
  static const user = DuotoneIconData(
    IconData(0xe4c2, fontFamily: _family),
    IconData(0xe4c3, fontFamily: _family),
  );
  static const userCheck = DuotoneIconData(
    IconData(0xeafa, fontFamily: _family),
    IconData(0xeafb, fontFamily: _family),
  );
  static const userCircle = DuotoneIconData(
    IconData(0xe4c4, fontFamily: _family),
    IconData(0xe4c5, fontFamily: _family),
  );
  static const userMinus = DuotoneIconData(
    IconData(0xe4ce, fontFamily: _family),
    IconData(0xe4cf, fontFamily: _family),
  );
  static const usersThree = DuotoneIconData(
    IconData(0xe68e, fontFamily: _family),
    IconData(0xe68f, fontFamily: _family),
  );
  static const warning = DuotoneIconData(
    IconData(0xe4e0, fontFamily: _family),
    IconData(0xe4e1, fontFamily: _family),
  );
  static const wind = DuotoneIconData(
    IconData(0xe5d2, fontFamily: _family),
    IconData(0xe5d3, fontFamily: _family),
  );
  static const wrench = DuotoneIconData(
    IconData(0xe5d4, fontFamily: _family),
    IconData(0xe5d5, fontFamily: _family),
  );
}
