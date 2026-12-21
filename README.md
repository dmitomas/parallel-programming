# ParallelProgramming — Лабораторная работа №5

Студент: Томашайтис Дмитрий Андреевич

Учебная группа: 6211-100503d

1. Для запуска кода откройте терминал разработчика Visual Studio в папке `prog1_mandelbrot_threads`
2. Установите зависимость через vcpkg: `vcpkg install --triplet x64-windows`
3. Скомпилируйте проект: `cl /O2 /EHsc /D_CRT_SECURE_NO_WARNINGS /I..\common /I.\vcpkg_installed\x64-windows\include main.cpp mandelbrotSerial.cpp mandelbrotThread.cpp ..\common\ppm.cpp /link /LIBPATH:.\vcpkg_installed\x64-windows\lib getopt.lib /out:mandelbrot.exe`
4. Скопируйте библиотеку `copy .\vcpkg_installed\x64-windows\bin\*.dll .` и запустите программу: `.\mandelbrot.exe -t 8`
