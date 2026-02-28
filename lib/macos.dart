part of 'cli_commands.dart';

/// Create macOS splash screen
void _createMacOSSplash({
  required String? imagePath,
  required String? darkImagePath,
  required String? color,
  required String? darkColor,
  required String? backgroundImage,
  required String? darkBackgroundImage,
  required bool fullscreen,
  required double? windowWidth,
  required double? windowHeight,
  required double? windowMinimumWidth,
  required double? windowMinimumHeight,
  required bool? windowButtonVisibility,
  required bool? skipTaskbar,
  bool? hideTitlebar,
  required bool? center,
  required String? animationType,
  required String? animationColor,
  required String? text,
  required String? textColor,
}) {
  _createMacOSBackground(
    colorString: color,
    darkColorString: darkColor,
    backgroundImageSource: backgroundImage,
    darkBackgroundImageSource: darkBackgroundImage,
  );

  _updateMacOSInfoPlist(
    fullscreen: fullscreen,
    windowWidth: windowWidth,
    windowHeight: windowHeight,
    windowMinimumWidth: windowMinimumWidth,
    windowMinimumHeight: windowMinimumHeight,
    windowButtonVisibility: windowButtonVisibility,
    skipTaskbar: skipTaskbar,
    hideTitlebar: hideTitlebar,
    center: center,
    animationType: animationType,
    animationColor: animationColor,
    text: text,
    textColor: textColor,
    color: color,
    darkColor: darkColor,
  );
}

void _createMacOSBackground({
  required String? colorString,
  required String? darkColorString,
  required String? backgroundImageSource,
  required String? darkBackgroundImageSource,
}) {
  if (colorString != null) {
    final background = Image(width: 1, height: 1);
    final redChannel = int.parse(colorString.substring(0, 2), radix: 16);
    final greenChannel = int.parse(colorString.substring(2, 4), radix: 16);
    final blueChannel = int.parse(colorString.substring(4, 6), radix: 16);
    background.clear(ColorRgb8(redChannel, greenChannel, blueChannel));
    final file = File(_flavorHelper.macOSLaunchBackgroundImage);
    file.createSync(recursive: true);
    file.writeAsBytesSync(encodePng(background));
  } else if (backgroundImageSource != null) {
    createBackgroundImage(
      imageDestination: _flavorHelper.macOSLaunchBackgroundImage,
      imageSource: backgroundImageSource,
    );
  }

  if (darkColorString != null) {
    final background = Image(height: 1, width: 1);
    final redChannel = int.parse(darkColorString.substring(0, 2), radix: 16);
    final greenChannel = int.parse(darkColorString.substring(2, 4), radix: 16);
    final blueChannel = int.parse(darkColorString.substring(4, 6), radix: 16);
    background.clear(ColorRgb8(redChannel, greenChannel, blueChannel));
    final file = File(_flavorHelper.macOSLaunchBackgroundImageDark);
    file.createSync(recursive: true);
    file.writeAsBytesSync(encodePng(background));
  } else if (darkBackgroundImageSource != null) {
    createBackgroundImage(
      imageDestination: _flavorHelper.macOSLaunchBackgroundImageDark,
      imageSource: darkBackgroundImageSource,
    );
  }

  _createMacOSBackgroundContentsJson(
    hasDark: darkColorString != null || darkBackgroundImageSource != null,
  );
}

void _createMacOSBackgroundContentsJson({required bool hasDark}) {
  final file =
      File('${_flavorHelper.macOSLaunchBackgroundImageset}Contents.json');
  file.createSync(recursive: true);

  final jsonContent = hasDark
      ? '''
{
  "images" : [
    {
      "filename" : "background.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "background_dark.png",
      "idiom" : "universal",
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "dark"
        }
      ],
      "scale" : "1x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
'''
      : '''
{
  "images" : [
    {
      "filename" : "background.png",
      "idiom" : "universal",
      "scale" : "1x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''';

  file.writeAsStringSync(jsonContent);
}

/// Update Info.plist for macOS to control dock visibility
void _updateMacOSInfoPlist({
  required bool fullscreen,
  required double? windowWidth,
  required double? windowHeight,
  required double? windowMinimumWidth,
  required double? windowMinimumHeight,
  required bool? windowButtonVisibility,
  required bool? skipTaskbar,
  bool? hideTitlebar,
  required bool? center,
  required String? animationType,
  required String? animationColor,
  required String? text,
  required String? textColor,
  required String? color,
  required String? darkColor,
}) {
  final file = File(_flavorHelper.macOSInfoPlistFile);
  if (!file.existsSync()) {
    print(
      'File ${_flavorHelper.macOSInfoPlistFile} not found.',
    );
    return;
  }

  print(
      '[macOS] Updating ${_flavorHelper.macOSInfoPlistFile} for dock visibility and window size');
  _updateMacOSInfoPlistFile(
    plistFile: _flavorHelper.macOSInfoPlistFile,
    fullscreen: fullscreen,
    windowWidth: windowWidth,
    windowHeight: windowHeight,
    windowMinimumWidth: windowMinimumWidth,
    windowMinimumHeight: windowMinimumHeight,
    windowButtonVisibility: windowButtonVisibility,
    skipTaskbar: skipTaskbar,
    hideTitlebar: hideTitlebar,
    center: center,
    animationType: animationType,
    animationColor: animationColor,
    text: text,
    textColor: textColor,
    color: color,
    darkColor: darkColor,
  );
}

/// Update Info.plist with dock visibility directive
void _updateMacOSInfoPlistFile({
  required String plistFile,
  required bool fullscreen,
  required double? windowWidth,
  required double? windowHeight,
  required double? windowMinimumWidth,
  required double? windowMinimumHeight,
  required bool? windowButtonVisibility,
  required bool? skipTaskbar,
  bool? hideTitlebar,
  required bool? center,
  required String? animationType,
  required String? animationColor,
  required String? text,
  required String? textColor,
  required String? color,
  required String? darkColor,
}) {
  final file = File(plistFile);
  final xmlDocument = XmlDocument.parse(file.readAsStringSync());
  final dict = xmlDocument.getElement('plist')?.getElement('dict');
  if (dict == null) {
    throw Exception('$plistFile plist dict element not found');
  }

  var elementFound = true;
  final lSUIElement = dict.children.whereType<XmlElement>().firstWhere(
    (element) {
      return element.innerText == 'LSUIElement';
    },
    orElse: () {
      final keyBuilder = XmlBuilder();
      keyBuilder.element(
        'key',
        nest: () {
          keyBuilder.text('LSUIElement');
        },
      );
      dict.children.add(keyBuilder.buildFragment());

      final valueBuilder = XmlBuilder();
      valueBuilder.element(
        'string',
        nest: () {
          valueBuilder.text(skipTaskbar == true ? '1' : '0');
        },
      );
      dict.children.add(valueBuilder.buildFragment());

      elementFound = false;
      return XmlElement(XmlName(''));
    },
  );

  if (elementFound && skipTaskbar != null) {
    final index = dict.children.indexOf(lSUIElement);
    final lSUIElementValue = dict.children[index + 1].following
        .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
    lSUIElementValue.replace(
        XmlElement(XmlName('string'))..innerText = skipTaskbar! ? '1' : '0');
  }

  if (windowWidth != null) {
    elementFound = true;
    final nSWindowWidth = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSWindowWidth';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSWindowWidth');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'real',
          nest: () {
            valueBuilder.text(windowWidth.toString());
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSWindowWidth);
      final nSWindowWidthValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSWindowWidthValue.replace(
          XmlElement(XmlName('real'))..innerText = windowWidth.toString());
    }
  }

  if (windowHeight != null) {
    elementFound = true;
    final nSWindowHeight = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSWindowHeight';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSWindowHeight');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'real',
          nest: () {
            valueBuilder.text(windowHeight.toString());
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSWindowHeight);
      final nSWindowHeightValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSWindowHeightValue.replace(
          XmlElement(XmlName('real'))..innerText = windowHeight.toString());
    }
  }

  if (windowMinimumWidth != null) {
    elementFound = true;
    final nSWindowMinWidth = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSWindowMinWidth';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSWindowMinWidth');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'real',
          nest: () {
            valueBuilder.text(windowMinimumWidth.toString());
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSWindowMinWidth);
      final nSWindowMinWidthValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSWindowMinWidthValue.replace(XmlElement(XmlName('real'))
        ..innerText = windowMinimumWidth.toString());
    }
  }

  if (windowMinimumHeight != null) {
    elementFound = true;
    final nSWindowMinHeight = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSWindowMinHeight';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSWindowMinHeight');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'real',
          nest: () {
            valueBuilder.text(windowMinimumHeight.toString());
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSWindowMinHeight);
      final nSWindowMinHeightValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSWindowMinHeightValue.replace(XmlElement(XmlName('real'))
        ..innerText = windowMinimumHeight.toString());
    }
  }

  if (windowButtonVisibility != null) {
    elementFound = true;
    final nSWindowButtonVisibility =
        dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSWindowButtonVisibility';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSWindowButtonVisibility');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(windowButtonVisibility! ? '1' : '0');
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSWindowButtonVisibility);
      final nSWindowButtonVisibilityValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSWindowButtonVisibilityValue.replace(XmlElement(XmlName('string'))
        ..innerText = (windowButtonVisibility! ? '1' : '0'));
    }
  }

  if (center != null && center!) {
    elementFound = true;
    final nSCenterWindow = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSCenterWindow';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSCenterWindow');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text('1');
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSCenterWindow);
      final nSCenterWindowValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSCenterWindowValue
          .replace(XmlElement(XmlName('string'))..innerText = '1');
    }
  }

  if (hideTitlebar != null) {
    elementFound = true;
    final nSHideTitlebar = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSHideTitlebar';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSHideTitlebar');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(hideTitlebar! ? '1' : '0');
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSHideTitlebar);
      final nSHideTitlebarValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSHideTitlebarValue.replace(XmlElement(XmlName('string'))
        ..innerText = (hideTitlebar! ? '1' : '0'));
    }
  }

  if (animationType != null) {
    elementFound = true;
    final nSAnimationType = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSAnimationType';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSAnimationType');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(animationType!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSAnimationType);
      final nSAnimationTypeValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSAnimationTypeValue
          .replace(XmlElement(XmlName('string'))..innerText = animationType!);
    }
  }

  if (animationColor != null) {
    elementFound = true;
    final nSAnimationColor = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSAnimationColor';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSAnimationColor');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(animationColor!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSAnimationColor);
      final nSAnimationColorValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSAnimationColorValue
          .replace(XmlElement(XmlName('string'))..innerText = animationColor!);
    }
  }

  if (text != null) {
    elementFound = true;
    final nSText = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSText';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSText');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(text!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSText);
      final nSTextValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSTextValue.replace(XmlElement(XmlName('string'))..innerText = text!);
    }
  }

  if (textColor != null) {
    elementFound = true;
    final nSTextColor = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSTextColor';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSTextColor');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(textColor!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSTextColor);
      final nSTextColorValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSTextColorValue
          .replace(XmlElement(XmlName('string'))..innerText = textColor!);
    }
  }

  if (color != null) {
    elementFound = true;
    final nSBackgroundColor = dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSBackgroundColor';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSBackgroundColor');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(color!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSBackgroundColor);
      final nSBackgroundColorValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSBackgroundColorValue
          .replace(XmlElement(XmlName('string'))..innerText = color!);
    }
  }

  if (darkColor != null) {
    elementFound = true;
    final nSDarkBackgroundColor =
        dict.children.whereType<XmlElement>().firstWhere(
      (element) {
        return element.innerText == 'NSDarkBackgroundColor';
      },
      orElse: () {
        final keyBuilder = XmlBuilder();
        keyBuilder.element(
          'key',
          nest: () {
            keyBuilder.text('NSDarkBackgroundColor');
          },
        );
        dict.children.add(keyBuilder.buildFragment());

        final valueBuilder = XmlBuilder();
        valueBuilder.element(
          'string',
          nest: () {
            valueBuilder.text(darkColor!);
          },
        );
        dict.children.add(valueBuilder.buildFragment());

        elementFound = false;
        return XmlElement(XmlName(''));
      },
    );

    if (elementFound) {
      final index = dict.children.indexOf(nSDarkBackgroundColor);
      final nSDarkBackgroundColorValue = dict.children[index + 1].following
          .firstWhere((element) => element.nodeType == XmlNodeType.ELEMENT);
      nSDarkBackgroundColorValue
          .replace(XmlElement(XmlName('string'))..innerText = darkColor!);
    }
  }

  file.writeAsStringSync(
    '${xmlDocument.toXmlString(pretty: true, indent: '	')}\n',
  );
}
