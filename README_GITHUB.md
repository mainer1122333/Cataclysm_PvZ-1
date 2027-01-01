# CATACLYSM 0.1 BETA — GitHub Actions Android build

This project includes a GitHub Actions workflow at `.github/workflows/android.yml`.

## Upload from Android
1. Create a new empty GitHub repository named `CATACLYSM` (or another name).
2. In the repository, use **Add file → Upload files**.
3. Upload the contents of this ZIP, including the hidden `.github` folder and `export_presets.cfg`.
4. Commit the files to `main` (or `master`).
5. Open the repository's **Actions** tab and select **CATACLYSM Android APK**.
6. Open the latest successful run. Under **Artifacts**, download `CATACLYSM-0.1-BETA-APK`.
7. Extract the downloaded artifact ZIP and install the APK on Android. If Android asks, allow installation from the browser/file manager you used.

## Notes
- The APK is a debug build for testing, not a Play Store release.
- This workflow has been prepared but not executed in this environment. If the build fails, send the red error log/screenshot and we can fix it.
- The project uses original placeholder graphics, not extracted PvZ assets.
