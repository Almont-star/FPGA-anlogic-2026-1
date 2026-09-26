@echo off
setlocal

set MS=C:\intelFPGA\18.1\modelsim_ase\win32aloem
set ROOT=C:\fpga\FPGA-anlogic-2026-1\fpga
set APP=%ROOT%\rtl\app
set REF=%ROOT%\rtl\reference
set SIM=%ROOT%\sim
set LOG=%SIM%\sim_results.txt

cd /d "%SIM%"

echo ================================================== > "%LOG%"
echo   XT_VISION SIMULATION RESULTS   %DATE% %TIME% >> "%LOG%"
echo ================================================== >> "%LOG%"

echo. >> "%LOG%"
echo [STEP 1] Compiling RTL and testbenches ... >> "%LOG%"
if exist work rd /s /q work
"%MS%\vlib.exe" work >> "%LOG%" 2>&1
"%MS%\vlog.exe" -quiet -work work "%APP%\alert_control.v" "%APP%\frame_metadata_cdc.v" "%APP%\gray_96.v" "%APP%\key_control.v" "%APP%\mode_control.v" "%APP%\motion_intrusion.v" "%APP%\red_mask_96.v" "%APP%\target_stats_96.v" "%APP%\video_mode_mux_96.v" "%APP%\vision_app_top.v" "%APP%\xt_osd_overlay.v" "%APP%\xt_status_formatter.v" "%APP%\xt_video_pipeline_96.v" "%REF%\edge_detect_96.v" "%SIM%\tb_alert_control.v" "%SIM%\tb_frame_metadata_cdc.v" "%SIM%\tb_gray_96.v" "%SIM%\tb_key_control.v" "%SIM%\tb_mode_control.v" "%SIM%\tb_motion_intrusion.v" "%SIM%\tb_red_mask.v" "%SIM%\tb_target_stats_96.v" "%SIM%\tb_video_mode_mux_96.v" "%SIM%\tb_vision_app_top.v" "%SIM%\tb_xt_osd_overlay.v" "%SIM%\tb_xt_video_pipeline_96.v" >> "%LOG%" 2>&1
echo [STEP 1 DONE] Any "** Error:" lines above mean a compile failure. >> "%LOG%"

echo. >> "%LOG%"
echo [STEP 2] Running 12 testbenches >> "%LOG%"
echo -------------------------------------------------- >> "%LOG%"

for %%T in (tb_gray_96 tb_video_mode_mux_96 tb_red_mask tb_target_stats_96 tb_key_control tb_mode_control tb_motion_intrusion tb_alert_control tb_xt_video_pipeline_96 tb_frame_metadata_cdc tb_xt_osd_overlay tb_vision_app_top) do call :runtb %%T

echo -------------------------------------------------- >> "%LOG%"
echo [DONE] >> "%LOG%"

echo.
echo ==================================================
echo   FINISHED
echo   Results saved to:
echo   %LOG%
echo ==================================================
echo.
echo Press any key to open the results file...
pause >nul
start notepad "%LOG%"
exit /b 0

:runtb
"%MS%\vsim.exe" -c -quiet -work work -l "%~1.log" -do "run -all; quit -f" work.%~1 >nul 2>&1
set R=UNKNOWN
findstr /C:"PASS" "%~1.log" >nul 2>&1 && set R=PASS
findstr /C:"Fatal" "%~1.log" >nul 2>&1 && set R=FAIL
findstr /C:"** Error" "%~1.log" >nul 2>&1 && set R=ERROR
echo   %~1 = %R% >> "%LOG%"
if "%R%"=="FAIL" for /f "tokens=*" %%L in ('findstr /C:"Fatal" "%~1.log"') do echo        %%L >> "%LOG%"
exit /b 0
