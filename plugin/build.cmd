@echo off
rem Builds besitz.asi and immersive-camping-update.asi. Needs Visual Studio 2019 or newer with C++, and the "sdk" folder from the sources of VISE 0.9.0.
rem   set VISE_SDK=C:\path\to\VISE\sdk     and start this from the "x64 Native Tools Command Prompt"
if "%VISE_SDK%"=="" echo Please set VISE_SDK first, see the top of this file. & exit /b 1
cl /nologo /LD /O2 /EHa /std:c++20 /utf-8 /W3 /MT /I "%VISE_SDK%\include" /I "%VISE_SDK%\cpp\include" /Fe:besitz.asi "%~dp0besitz.cpp" /link /INCREMENTAL:NO user32.lib
cl /nologo /LD /O2 /EHsc /std:c++20 /utf-8 /W4 /MT /I "%VISE_SDK%\include" /I "%VISE_SDK%\cpp\include" /Fe:immersive-camping-update.asi "%~dp0update.cpp" /link /INCREMENTAL:NO winhttp.lib bcrypt.lib
