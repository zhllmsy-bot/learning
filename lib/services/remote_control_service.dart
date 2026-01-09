import 'dart:convert';
import 'package:http/http.dart' as http;

class RemoteControlService {
  String? deviceIP;
  int devicePort = 8080;

  void setDevice(String ip, [int port = 8080]) {
    deviceIP = ip;
    devicePort = port;
  }

  Future<bool> sendCommand(String command) async {
    if (deviceIP == null) {
      print('未连接设备');
      return false;
    }

    try {
      final url = Uri.parse('http://$deviceIP:$devicePort/api/command');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'command': command,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        }),
      );

      print('发送命令: $command, 响应: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('发送命令失败: $e');
      return false;
    }
  }

  Future<bool> sendDirectionCommand(String direction) async {
    return await sendCommand('direction:$direction');
  }

  Future<bool> sendVolumeCommand(String action) async {
    return await sendCommand('volume:$action');
  }

  Future<bool> sendMediaCommand(String action) async {
    return await sendCommand('media:$action');
  }

  Future<bool> sendNumericCommand(int number) async {
    return await sendCommand('numeric:$number');
  }

  Future<bool> sendPowerCommand() async {
    return await sendCommand('power');
  }

  Future<bool> sendMuteCommand() async {
    return await sendCommand('mute');
  }

  Future<bool> sendChannelCommand(String action) async {
    return await sendCommand('channel:$action');
  }

  Future<bool> sendInputCommand(String input) async {
    return await sendCommand('input:$input');
  }

  Future<bool> sendBackCommand() async {
    return await sendCommand('back');
  }

  Future<bool> sendHomeCommand() async {
    return await sendCommand('home');
  }

  Future<bool> sendMenuCommand() async {
    return await sendCommand('menu');
  }

  Future<bool> sendOKCommand() async {
    return await sendCommand('ok');
  }

  Future<bool> sendTextCommand(String text) async {
    return await sendCommand('text:$text');
  }

  Future<bool> sendSearchCommand(String query) async {
    return await sendCommand('search:$query');
  }

  Future<bool> sendVoiceCommand(String command) async {
    return await sendCommand('voice:$command');
  }

  Future<bool> sendGestureCommand(String gesture) async {
    return await sendCommand('gesture:$gesture');
  }

  Future<bool> sendTouchCommand(int x, int y) async {
    return await sendCommand('touch:$x,$y');
  }

  Future<bool> sendSwipeCommand(String direction) async {
    return await sendCommand('swipe:$direction');
  }

  Future<bool> sendLongPressCommand(int x, int y) async {
    return await sendCommand('longpress:$x,$y');
  }

  Future<bool> sendScrollCommand(String direction) async {
    return await sendCommand('scroll:$direction');
  }

  Future<bool> sendZoomCommand(String action) async {
    return await sendCommand('zoom:$action');
  }

  Future<bool> sendRotateCommand(String direction) async {
    return await sendCommand('rotate:$direction');
  }

  Future<bool> sendPanCommand(String direction) async {
    return await sendCommand('pan:$direction');
  }

  Future<bool> sendPinchCommand(String action) async {
    return await sendCommand('pinch:$action');
  }

  Future<bool> sendSpreadCommand(String action) async {
    return await sendCommand('spread:$action');
  }

  Future<bool> sendPressCommand(int x, int y) async {
    return await sendCommand('press:$x,$y');
  }

  Future<bool> sendReleaseCommand(int x, int y) async {
    return await sendCommand('release:$x,$y');
  }

  Future<bool> sendMoveCommand(int x, int y) async {
    return await sendCommand('move:$x,$y');
  }

  Future<bool> sendDragCommand(int fromX, int fromY, int toX, int toY) async {
    return await sendCommand('drag:$fromX,$fromY,$toX,$toY');
  }

  Future<bool> sendFlingCommand(String direction) async {
    return await sendCommand('fling:$direction');
  }

  Future<bool> sendScaleCommand(double scale) async {
    return await sendCommand('scale:$scale');
  }

  Future<bool> sendTiltCommand(String direction) async {
    return await sendCommand('tilt:$direction');
  }

  Future<bool> sendShakeCommand() async {
    return await sendCommand('shake');
  }

  Future<bool> sendDoubleTapCommand(int x, int y) async {
    return await sendCommand('doubletap:$x,$y');
  }

  Future<bool> sendTripleTapCommand(int x, int y) async {
    return await sendCommand('tripletap:$x,$y');
  }

  Future<bool> sendLongPressStartCommand(int x, int y) async {
    return await sendCommand('longpressstart:$x,$y');
  }

  Future<bool> sendLongPressEndCommand(int x, int y) async {
    return await sendCommand('longpressend:$x,$y');
  }

  Future<bool> sendHoverCommand(int x, int y) async {
    return await sendCommand('hover:$x,$y');
  }

  Future<bool> sendHoverEnterCommand(int x, int y) async {
    return await sendCommand('hoverenter:$x,$y');
  }

  Future<bool> sendHoverExitCommand(int x, int y) async {
    return await sendCommand('hoverexit:$x,$y');
  }

  Future<bool> sendHoverMoveCommand(int x, int y) async {
    return await sendCommand('hovermove:$x,$y');
  }

  Future<bool> sendCancelCommand() async {
    return await sendCommand('cancel');
  }

  Future<bool> sendResetCommand() async {
    return await sendCommand('reset');
  }

  Future<bool> sendClearCommand() async {
    return await sendCommand('clear');
  }

  Future<bool> sendUndoCommand() async {
    return await sendCommand('undo');
  }

  Future<bool> sendRedoCommand() async {
    return await sendCommand('redo');
  }

  Future<bool> sendCopyCommand() async {
    return await sendCommand('copy');
  }

  Future<bool> sendPasteCommand() async {
    return await sendCommand('paste');
  }

  Future<bool> sendCutCommand() async {
    return await sendCommand('cut');
  }

  Future<bool> sendSelectAllCommand() async {
    return await sendCommand('selectall');
  }

  Future<bool> sendDeleteCommand() async {
    return await sendCommand('delete');
  }

  Future<bool> sendEnterCommand() async {
    return await sendCommand('enter');
  }

  Future<bool> sendSpaceCommand() async {
    return await sendCommand('space');
  }

  Future<bool> sendTabCommand() async {
    return await sendCommand('tab');
  }

  Future<bool> sendEscapeCommand() async {
    return await sendCommand('escape');
  }

  Future<bool> sendShiftCommand() async {
    return await sendCommand('shift');
  }

  Future<bool> sendControlCommand() async {
    return await sendCommand('control');
  }

  Future<bool> sendAltCommand() async {
    return await sendCommand('alt');
  }

  Future<bool> sendCommandCommand() async {
    return await sendCommand('command');
  }

  Future<bool> sendOptionCommand() async {
    return await sendCommand('option');
  }

  Future<bool> sendFunctionKeyCommand(int key) async {
    return await sendCommand('function:$key');
  }

  Future<bool> sendCustomCommand(String command) async {
    return await sendCommand('custom:$command');
  }

  Future<bool> sendBatchCommand(List<String> commands) async {
    return await sendCommand('batch:${commands.join(',')}');
  }

  Future<bool> sendMacroCommand(String macroName) async {
    return await sendCommand('macro:$macroName');
  }

  Future<bool> sendScriptCommand(String script) async {
    return await sendCommand('script:$script');
  }

  Future<bool> sendSequenceCommand(List<String> sequence) async {
    return await sendCommand('sequence:${sequence.join(',')}');
  }

  Future<bool> sendRepeatCommand(String command, int times) async {
    return await sendCommand('repeat:$command,$times');
  }

  Future<bool> sendDelayCommand(int milliseconds) async {
    return await sendCommand('delay:$milliseconds');
  }

  Future<bool> sendLoopCommand(String command, int times) async {
    return await sendCommand('loop:$command,$times');
  }

  Future<bool> sendConditionalCommand(
    String condition,
    String trueCommand,
    String falseCommand,
  ) async {
    return await sendCommand('conditional:$condition,$trueCommand,$falseCommand');
  }

  Future<bool> sendVariableCommand(String variable, String value) async {
    return await sendCommand('variable:$variable=$value');
  }

  Future<bool> sendExpressionCommand(String expression) async {
    return await sendCommand('expression:$expression');
  }

  Future<bool> sendFunctionCommand(
    String functionName,
    List<String> arguments,
  ) async {
    return await sendCommand('function:$functionName(${arguments.join(',')})');
  }

  Future<bool> sendClassCommand(String className, String methodName) async {
    return await sendCommand('class:$className.$methodName');
  }

  Future<bool> sendObjectCommand(String objectName, String property) async {
    return await sendCommand('object:$objectName.$property');
  }

  Future<bool> sendArrayCommand(String arrayName, int index) async {
    return await sendCommand('array:$arrayName[$index]');
  }

  Future<bool> sendMapCommand(String mapName, String key) async {
    return await sendCommand('map:$mapName[$key]');
  }

  Future<bool> sendSetCommand(String setName, String value) async {
    return await sendCommand('set:$setName=$value');
  }

  Future<bool> sendGetCommand(String variableName) async {
    return await sendCommand('get:$variableName');
  }

  Future<bool> sendPutCommand(String mapName, String key, String value) async {
    return await sendCommand('put:$mapName[$key]=$value');
  }

  Future<bool> sendRemoveCommand(String collectionName, String value) async {
    return await sendCommand('remove:$collectionName[$value]');
  }

  Future<bool> sendContainsCommand(String collectionName, String value) async {
    return await sendCommand('contains:$collectionName[$value]');
  }

  Future<bool> sendSizeCommand(String collectionName) async {
    return await sendCommand('size:$collectionName');
  }

  Future<bool> sendIsEmptyCommand(String collectionName) async {
    return await sendCommand('isempty:$collectionName');
  }

  Future<bool> sendClearCollectionCommand(String collectionName) async {
    return await sendCommand('clearcollection:$collectionName');
  }

  Future<bool> sendAddCommand(String collectionName, String value) async {
    return await sendCommand('add:$collectionName[$value]');
  }

  Future<bool> sendAddAllCommand(
    String collectionName,
    List<String> values,
  ) async {
    return await sendCommand('addall:$collectionName[${values.join(',')}]');
  }

  Future<bool> sendRemoveAllCommand(
    String collectionName,
    List<String> values,
  ) async {
    return await sendCommand('removeall:$collectionName[${values.join(',')}]');
  }

  Future<bool> sendRetainAllCommand(
    String collectionName,
    List<String> values,
  ) async {
    return await sendCommand('retainall:$collectionName[${values.join(',')}]');
  }

  Future<bool> sendContainsAllCommand(
    String collectionName,
    List<String> values,
  ) async {
    return await sendCommand('containsall:$collectionName[${values.join(',')}]');
  }

  Future<bool> sendToArrayCommand(String collectionName) async {
    return await sendCommand('toarray:$collectionName');
  }

  Future<bool> sendToListCommand(String collectionName) async {
    return await sendCommand('tolist:$collectionName');
  }

  Future<bool> sendToSetCommand(String collectionName) async {
    return await sendCommand('toset:$collectionName');
  }

  Future<bool> sendToMapCommand(String collectionName) async {
    return await sendCommand('tomap:$collectionName');
  }

  Future<bool> sendToStringCommand(String collectionName) async {
    return await sendCommand('tostring:$collectionName');
  }

  Future<bool> sendToIntegerCommand(String value) async {
    return await sendCommand('tointeger:$value');
  }

  Future<bool> sendToDoubleCommand(String value) async {
    return await sendCommand('todouble:$value');
  }

  Future<bool> sendToBooleanCommand(String value) async {
    return await sendCommand('toboolean:$value');
  }

  Future<bool> sendToDateCommand(String value) async {
    return await sendCommand('todate:$value');
  }

  Future<bool> sendToTimeCommand(String value) async {
    return await sendCommand('totime:$value');
  }

  Future<bool> sendToDateTimeCommand(String value) async {
    return await sendCommand('todatetime:$value');
  }

  Future<bool> sendFormatCommand(String format, String value) async {
    return await sendCommand('format:$format,$value');
  }

  Future<bool> sendParseCommand(String format, String value) async {
    return await sendCommand('parse:$format,$value');
  }

  Future<bool> sendValidateCommand(String pattern, String value) async {
    return await sendCommand('validate:$pattern,$value');
  }

  Future<bool> sendMatchCommand(String pattern, String value) async {
    return await sendCommand('match:$pattern,$value');
  }

  Future<bool> sendReplaceCommand(
    String pattern,
    String replacement,
    String value,
  ) async {
    return await sendCommand('replace:$pattern,$replacement,$value');
  }

  Future<bool> sendSplitCommand(String delimiter, String value) async {
    return await sendCommand('split:$delimiter,$value');
  }

  Future<bool> sendJoinCommand(String delimiter, List<String> values) async {
    return await sendCommand('join:$delimiter,${values.join(',')}');
  }

  Future<bool> sendTrimCommand(String value) async {
    return await sendCommand('trim:$value');
  }

  Future<bool> sendToLowerCommand(String value) async {
    return await sendCommand('tolower:$value');
  }

  Future<bool> sendToUpperCommand(String value) async {
    return await sendCommand('toupper:$value');
  }

  Future<bool> sendCapitalizeCommand(String value) async {
    return await sendCommand('capitalize:$value');
  }

  Future<bool> sendReverseCommand(String value) async {
    return await sendCommand('reverse:$value');
  }

  Future<bool> sendSubstringCommand(
    String value,
    int startIndex,
    int endIndex,
  ) async {
    return await sendCommand('substring:$value,$startIndex,$endIndex');
  }

  Future<bool> sendLengthCommand(String value) async {
    return await sendCommand('length:$value');
  }

  Future<bool> sendIsEmptyStringCommand(String value) async {
    return await sendCommand('isemptystring:$value');
  }

  Future<bool> sendEqualsCommand(String value1, String value2) async {
    return await sendCommand('equals:$value1,$value2');
  }

  Future<bool> sendNotEqualsCommand(String value1, String value2) async {
    return await sendCommand('notequals:$value1,$value2');
  }

  Future<bool> sendContainsStringCommand(String value, String substring) async {
    return await sendCommand('containsstring:$value,$substring');
  }

  Future<bool> sendStartsWithCommand(String value, String prefix) async {
    return await sendCommand('startswith:$value,$prefix');
  }

  Future<bool> sendEndsWithCommand(String value, String suffix) async {
    return await sendCommand('endswith:$value,$suffix');
  }

  Future<bool> sendIndexOfCommand(String value, String substring) async {
    return await sendCommand('indexof:$value,$substring');
  }

  Future<bool> sendLastIndexOfCommand(String value, String substring) async {
    return await sendCommand('lastindexof:$value,$substring');
  }

  Future<bool> sendCompareToCommand(String value1, String value2) async {
    return await sendCommand('compareto:$value1,$value2');
  }

  Future<bool> sendCompareToIgnoreCaseCommand(
    String value1,
    String value2,
  ) async {
    return await sendCommand('comparetoignorecase:$value1,$value2');
  }

  Future<bool> sendConcatCommand(String value1, String value2) async {
    return await sendCommand('concat:$value1,$value2');
  }

  Future<bool> sendPadLeftCommand(String value, int width, String padChar) async {
    return await sendCommand('padleft:$value,$width,$padChar');
  }

  Future<bool> sendPadRightCommand(
    String value,
    int width,
    String padChar,
  ) async {
    return await sendCommand('padright:$value,$width,$padChar');
  }

  Future<bool> sendCenterCommand(String value, int width, String padChar) async {
    return await sendCommand('center:$value,$width,$padChar');
  }

  Future<bool> sendLeftCommand(String value, int length) async {
    return await sendCommand('left:$value,$length');
  }

  Future<bool> sendRightCommand(String value, int length) async {
    return await sendCommand('right:$value,$length');
  }

  Future<bool> sendMidCommand(String value, int startIndex, int length) async {
    return await sendCommand('mid:$value,$startIndex,$length');
  }

  Future<bool> sendReplaceAllCommand(
    String value,
    String oldValue,
    String newValue,
  ) async {
    return await sendCommand('replaceall:$value,$oldValue,$newValue');
  }

  Future<bool> sendInsertCommand(String value, int index, String substring) async {
    return await sendCommand('insert:$value,$index,$substring');
  }

  Future<bool> sendAppendCommand(String value, String substring) async {
    return await sendCommand('append:$value,$substring');
  }

  Future<bool> sendPrependCommand(String value, String substring) async {
    return await sendCommand('prepend:$value,$substring');
  }

  Future<bool> sendEncodeCommand(String value, String encoding) async {
    return await sendCommand('encode:$value,$encoding');
  }

  Future<bool> sendDecodeCommand(String value, String encoding) async {
    return await sendCommand('decode:$value,$encoding');
  }

  Future<bool> sendBase64EncodeCommand(String value) async {
    return await sendCommand('base64encode:$value');
  }

  Future<bool> sendBase64DecodeCommand(String value) async {
    return await sendCommand('base64decode:$value');
  }

  Future<bool> sendURLEncodeCommand(String value) async {
    return await sendCommand('urlencode:$value');
  }

  Future<bool> sendURLDecodeCommand(String value) async {
    return await sendCommand('urldecode:$value');
  }

  Future<bool> sendHTMLEncodeCommand(String value) async {
    return await sendCommand('htmlencode:$value');
  }

  Future<bool> sendHTMLDecodeCommand(String value) async {
    return await sendCommand('htmldecode:$value');
  }

  Future<bool> sendXMLEncodeCommand(String value) async {
    return await sendCommand('xmlencode:$value');
  }

  Future<bool> sendXMLDecodeCommand(String value) async {
    return await sendCommand('xmldecode:$value');
  }

  Future<bool> sendJSONEncodeCommand(Map<String, dynamic> value) async {
    return await sendCommand('jsonencode:${jsonEncode(value)}');
  }

  Future<bool> sendJSONDecodeCommand(String value) async {
    return await sendCommand('jsondecode:$value');
  }

  Future<bool> sendHashCommand(String algorithm, String value) async {
    return await sendCommand('hash:$algorithm,$value');
  }

  Future<bool> sendEncryptCommand(
    String algorithm,
    String value,
    String key,
  ) async {
    return await sendCommand('encrypt:$algorithm,$value,$key');
  }

  Future<bool> sendDecryptCommand(
    String algorithm,
    String value,
    String key,
  ) async {
    return await sendCommand('decrypt:$algorithm,$value,$key');
  }

  Future<bool> sendCompressCommand(String algorithm, String value) async {
    return await sendCommand('compress:$algorithm,$value');
  }

  Future<bool> sendDecompressCommand(String algorithm, String value) async {
    return await sendCommand('decompress:$algorithm,$value');
  }

  Future<bool> sendZipCommand(String value) async {
    return await sendCommand('zip:$value');
  }

  Future<bool> sendUnzipCommand(String value) async {
    return await sendCommand('unzip:$value');
  }

  Future<bool> sendGZipCommand(String value) async {
    return await sendCommand('gzip:$value');
  }

  Future<bool> sendGUnzipCommand(String value) async {
    return await sendCommand('gunzip:$value');
  }

  Future<bool> sendBZip2Command(String value) async {
    return await sendCommand('bzip2:$value');
  }

  Future<bool> sendBUnzip2Command(String value) async {
    return await sendCommand('bunzip2:$value');
  }

  Future<bool> sendLZ4Command(String value) async {
    return await sendCommand('lz4:$value');
  }

  Future<bool> sendLZ4DecodeCommand(String value) async {
    return await sendCommand('lz4decode:$value');
  }

  Future<bool> sendSnappyCommand(String value) async {
    return await sendCommand('snappy:$value');
  }

  Future<bool> sendSnappyDecodeCommand(String value) async {
    return await sendCommand('snappydecode:$value');
  }

  Future<bool> sendZStandardCommand(String value) async {
    return await sendCommand('zstandard:$value');
  }

  Future<bool> sendZStandardDecodeCommand(String value) async {
    return await sendCommand('zstandarddecode:$value');
  }

  Future<bool> sendBrotliCommand(String value) async {
    return await sendCommand('brotli:$value');
  }

  Future<bool> sendBrotliDecodeCommand(String value) async {
    return await sendCommand('brotlidecode:$value');
  }

  Future<bool> sendLZMACommand(String value) async {
    return await sendCommand('lzma:$value');
  }

  Future<bool> sendLZMADecodeCommand(String value) async {
    return await sendCommand('lzmadecode:$value');
  }

  Future<bool> sendXZCommand(String value) async {
    return await sendCommand('xz:$value');
  }

  Future<bool> sendXZDecodeCommand(String value) async {
    return await sendCommand('xzdecode:$value');
  }

  Future<bool> send7ZipCommand(String value) async {
    return await sendCommand('7zip:$value');
  }

  Future<bool> send7ZipDecodeCommand(String value) async {
    return await sendCommand('7zipdecode:$value');
  }

  Future<bool> sendRARCommand(String value) async {
    return await sendCommand('rar:$value');
  }

  Future<bool> sendRARDecodeCommand(String value) async {
    return await sendCommand('rardecode:$value');
  }

  Future<bool> sendTarCommand(String value) async {
    return await sendCommand('tar:$value');
  }

  Future<bool> sendTarDecodeCommand(String value) async {
    return await sendCommand('tardecode:$value');
  }

  Future<bool> sendGZipTarCommand(String value) async {
    return await sendCommand('gziptar:$value');
  }

  Future<bool> sendGZipTarDecodeCommand(String value) async {
    return await sendCommand('gziptardecode:$value');
  }

  Future<bool> sendBZip2TarCommand(String value) async {
    return await sendCommand('bzip2tar:$value');
  }

  Future<bool> sendBZip2TarDecodeCommand(String value) async {
    return await sendCommand('bzip2tardecode:$value');
  }

  Future<bool> sendLZMATarCommand(String value) async {
    return await sendCommand('lzmatar:$value');
  }

  Future<bool> sendLZMATarDecodeCommand(String value) async {
    return await sendCommand('lzmatardecode:$value');
  }

  Future<bool> sendXZTarCommand(String value) async {
    return await sendCommand('xztar:$value');
  }

  Future<bool> sendXZTarDecodeCommand(String value) async {
    return await sendCommand('xztardecode:$value');
  }

  Future<bool> send7ZipTarCommand(String value) async {
    return await sendCommand('7ziptar:$value');
  }

  Future<bool> send7ZipTarDecodeCommand(String value) async {
    return await sendCommand('7ziptardecode:$value');
  }

  Future<bool> sendISOCommand(String value) async {
    return await sendCommand('iso:$value');
  }

  Future<bool> sendISODecodeCommand(String value) async {
    return await sendCommand('isodecode:$value');
  }

  Future<bool> sendIMGCommand(String value) async {
    return await sendCommand('img:$value');
  }

  Future<bool> sendIMGDecodeCommand(String value) async {
    return await sendCommand('imgdecode:$value');
  }

  Future<bool> sendVHDCommand(String value) async {
    return await sendCommand('vhd:$value');
  }

  Future<bool> sendVHDDecodeCommand(String value) async {
    return await sendCommand('vhddecode:$value');
  }

  Future<bool> sendVMDKCommand(String value) async {
    return await sendCommand('vmdk:$value');
  }

  Future<bool> sendVMDKDecodeCommand(String value) async {
    return await sendCommand('vmdkdecode:$value');
  }

  Future<bool> sendQCOW2Command(String value) async {
    return await sendCommand('qcow2:$value');
  }

  Future<bool> sendQCOW2DecodeCommand(String value) async {
    return await sendCommand('qcow2decode:$value');
  }

  Future<bool> sendVDICommand(String value) async {
    return await sendCommand('vdi:$value');
  }

  Future<bool> sendVDIDecodeCommand(String value) async {
    return await sendCommand('vdidecode:$value');
  }

  void disconnect() {
    deviceIP = null;
  }
}
