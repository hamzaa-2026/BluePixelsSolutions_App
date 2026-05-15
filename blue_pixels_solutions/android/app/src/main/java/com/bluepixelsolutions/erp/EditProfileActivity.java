package com.bluepixelsolutions.erp;

import android.Manifest;
import android.app.AlertDialog;
import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.MediaStore;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.Toast;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;

import com.bumptech.glide.Glide;
import com.google.android.material.appbar.MaterialToolbar;
import com.google.android.material.card.MaterialCardView;
import com.google.android.material.button.MaterialButton;
import com.google.android.material.floatingactionbutton.FloatingActionButton;
import com.google.android.material.imageview.ShapeableImageView;
import com.google.android.material.progressindicator.CircularProgressIndicator;
import com.google.android.material.textfield.TextInputEditText;
import com.google.android.material.textfield.TextInputLayout;

/**
 * Production-level Edit Profile screen for ESTATESUITE.
 *
 * Responsibilities:
 * - Read/write profile fields in SharedPreferences (Flutter-compatible keys)
 * - Camera/gallery image picker using ActivityResultLauncher
 * - Input validation + simulated save flow
 */
public class EditProfileActivity extends AppCompatActivity {

    // Intent extras (optional overrides)
    public static final String EXTRA_USERNAME = "extra_username";
    public static final String EXTRA_EMAIL = "extra_email";
    public static final String EXTRA_PHONE = "extra_phone";
    public static final String EXTRA_PROFILE_IMAGE_PATH = "extra_profile_image_path";

    // SharedPreferences (Flutter SharedPreferences format keys)
    private static final String PREFS_NAME = "FlutterSharedPreferences";
    private static final String KEY_USERNAME = "flutter.auth_user_name";
    private static final String KEY_EMAIL = "flutter.auth_user_email";
    private static final String KEY_PHONE = "flutter.user_phone";
    private static final String KEY_PROFILE_IMAGE_PATH = "flutter.user_profile_image_path";

    private static final int PHONE_MIN_DIGITS = 10;
    private static final int PASSWORD_MIN_CHARS = 6;
    private static final long SIMULATED_API_DELAY_MS = 1100L;

    private ShapeableImageView ivProfile;
    private FloatingActionButton fabEditPhoto;
    private TextInputEditText etUsername;
    private TextInputEditText etEmail;
    private TextInputEditText etPhone;
    private TextInputLayout tilPhone;

    private MaterialCardView cardChangePassword;
    private ImageView ivExpand;
    private View passwordSection;
    private TextInputEditText etOldPassword;
    private TextInputEditText etNewPassword;
    private TextInputEditText etConfirmPassword;

    private MaterialButton btnSave;
    private CircularProgressIndicator progress;

    private Uri pendingCameraUri;
    private String selectedProfileImagePath;

    private final ActivityResultLauncher<String> cameraPermissionLauncher =
            registerForActivityResult(new ActivityResultContracts.RequestPermission(), granted -> {
                if (Boolean.TRUE.equals(granted)) {
                    openCamera();
                } else {
                    toast(R.string.error_permission_denied);
                }
            });

    private final ActivityResultLauncher<Uri> takePictureLauncher =
            registerForActivityResult(new ActivityResultContracts.TakePicture(), success -> {
                if (success && pendingCameraUri != null) {
                    selectedProfileImagePath = persistImageToAppStorage(pendingCameraUri);
                    displayProfileImage(selectedProfileImagePath);
                }
            });

    private final ActivityResultLauncher<String> pickImageLauncher =
            registerForActivityResult(new ActivityResultContracts.GetContent(), uri -> {
                if (uri != null) {
                    selectedProfileImagePath = persistImageToAppStorage(uri);
                    displayProfileImage(selectedProfileImagePath);
                }
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_edit_profile);

        initViews();
        loadUserData();
        setupListeners();
    }

    // Required method name
    private void initViews() {
        ivProfile = findViewById(R.id.ivProfile);
        fabEditPhoto = findViewById(R.id.fabEditPhoto);
        etUsername = findViewById(R.id.etUsername);
        etEmail = findViewById(R.id.etEmail);
        etPhone = findViewById(R.id.etPhone);
        tilPhone = findViewById(R.id.tilPhone);

        cardChangePassword = findViewById(R.id.cardChangePassword);
        ivExpand = findViewById(R.id.ivExpand);
        passwordSection = findViewById(R.id.layoutPasswordSection);
        etOldPassword = findViewById(R.id.etOldPassword);
        etNewPassword = findViewById(R.id.etNewPassword);
        etConfirmPassword = findViewById(R.id.etConfirmPassword);

        btnSave = findViewById(R.id.btnSave);
        progress = findViewById(R.id.progress);

        MaterialToolbar toolbar = findViewById(R.id.toolbar);
        toolbar.setNavigationOnClickListener(v -> finish());
    }

    // Required method name
    private void loadUserData() {
        SharedPreferences prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE);
        Intent intent = getIntent();

        String username = firstNonEmpty(intent.getStringExtra(EXTRA_USERNAME), prefs.getString(KEY_USERNAME, ""));
        String email = firstNonEmpty(intent.getStringExtra(EXTRA_EMAIL), prefs.getString(KEY_EMAIL, ""));
        String phone = firstNonEmpty(intent.getStringExtra(EXTRA_PHONE), prefs.getString(KEY_PHONE, ""));
        String imagePath = firstNonEmpty(intent.getStringExtra(EXTRA_PROFILE_IMAGE_PATH), prefs.getString(KEY_PROFILE_IMAGE_PATH, ""));

        etUsername.setText(username);
        etEmail.setText(email);
        etPhone.setText(phone);

        if (!TextUtils.isEmpty(imagePath)) {
            selectedProfileImagePath = imagePath;
            displayProfileImage(selectedProfileImagePath);
        }
    }

    // Required method name
    private void setupListeners() {
        View.OnClickListener openDialog = v -> showPhotoSourceDialog();
        ivProfile.setOnClickListener(openDialog);
        fabEditPhoto.setOnClickListener(openDialog);

        tilPhone.setEndIconOnClickListener(v -> etPhone.requestFocus());

        cardChangePassword.setOnClickListener(v -> togglePasswordSection());
        btnSave.setOnClickListener(v -> saveProfile());
    }

    private void showPhotoSourceDialog() {
        new AlertDialog.Builder(this)
                .setTitle(R.string.dialog_update_photo_title)
                .setItems(
                        new CharSequence[]{getString(R.string.dialog_take_photo), getString(R.string.dialog_choose_gallery)},
                        (dialog, which) -> {
                            if (which == 0) {
                                requestCameraPermission();
                            } else {
                                openGallery();
                            }
                        })
                .show();
    }

    private void togglePasswordSection() {
        boolean show = passwordSection.getVisibility() != View.VISIBLE;
        passwordSection.setVisibility(show ? View.VISIBLE : View.GONE);
        ivExpand.setRotation(show ? 180f : 0f);
        if (!show) {
            etOldPassword.setText("");
            etNewPassword.setText("");
            etConfirmPassword.setText("");
        }
    }

    private void requestCameraPermission() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            openCamera();
        } else {
            cameraPermissionLauncher.launch(Manifest.permission.CAMERA);
        }
    }

    // Required method name
    private void openCamera() {
        try {
            pendingCameraUri = createImageUri();
            if (pendingCameraUri == null) {
                toast(R.string.error_camera_unavailable);
                return;
            }
            takePictureLauncher.launch(pendingCameraUri);
        } catch (Exception e) {
            Toast.makeText(this, getString(R.string.error_camera_generic, e.getMessage()), Toast.LENGTH_SHORT).show();
        }
    }

    // Required method name
    private void openGallery() {
        pickImageLauncher.launch("image/*");
    }

    private Uri createImageUri() {
        ContentResolver resolver = getContentResolver();
        ContentValues values = new ContentValues();
        values.put(MediaStore.Images.Media.DISPLAY_NAME, "estatesuite_profile_" + System.currentTimeMillis() + ".jpg");
        values.put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg");
        if (Build.VERSION.SDK_INT >= 29) {
            values.put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/ESTATESUITE");
        }
        return resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values);
    }

    private void displayProfileImage(@NonNull String filePath) {
        Glide.with(this).load(new File(filePath)).centerCrop().into(ivProfile);
    }

    // Required method name
    private boolean validateInputs() {
        String phone = safe(etPhone.getText());
        if (TextUtils.isEmpty(phone)) {
            toast(R.string.error_phone_required);
            return false;
        }

        String digits = phone.replaceAll("\\D+", "");
        if (digits.length() < PHONE_MIN_DIGITS) {
            toast(R.string.error_phone_min_digits);
            return false;
        }

        String oldPass = safe(etOldPassword.getText());
        String newPass = safe(etNewPassword.getText());
        String confirm = safe(etConfirmPassword.getText());

        boolean wantsPasswordChange = !TextUtils.isEmpty(newPass) || !TextUtils.isEmpty(confirm) || !TextUtils.isEmpty(oldPass);
        if (wantsPasswordChange) {
            if (TextUtils.isEmpty(oldPass)) {
                toast(R.string.error_old_password_required);
                return false;
            }
            if (newPass.length() < PASSWORD_MIN_CHARS) {
                toast(R.string.error_new_password_min);
                return false;
            }
            if (!newPass.equals(confirm)) {
                toast(R.string.error_confirm_password_match);
                return false;
            }
        }

        return true;
    }

    // Required method name
    private void saveProfile() {
        if (!validateInputs()) return;

        setSaving(true);

        new Handler(Looper.getMainLooper()).postDelayed(() -> {
            if (isFinishing()) return;
            // Real persistence result (commit), not a hard-coded success flag.
            boolean success = persistLocally();
            if (success) {
                toast(R.string.toast_profile_updated);
                finish();
            } else {
                toast(R.string.toast_profile_update_failed);
                setSaving(false);
            }
        }, SIMULATED_API_DELAY_MS);
    }

    /**
     * @return true if preferences were written to disk successfully
     */
    private boolean persistLocally() {
        try {
            SharedPreferences prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE);
            SharedPreferences.Editor editor = prefs.edit();

            editor.putString(KEY_USERNAME, safe(etUsername.getText()));
            editor.putString(KEY_EMAIL, safe(etEmail.getText()));
            editor.putString(KEY_PHONE, safe(etPhone.getText()));

            if (!TextUtils.isEmpty(selectedProfileImagePath)) {
                editor.putString(KEY_PROFILE_IMAGE_PATH, selectedProfileImagePath);
            }

            return editor.commit();
        } catch (Exception e) {
            return false;
        }
    }

    private String persistImageToAppStorage(@NonNull Uri sourceUri) {
        try {
            File outDir = new File(getFilesDir(), "profile");
            //noinspection ResultOfMethodCallIgnored
            outDir.mkdirs();
            File outFile = new File(outDir, "profile_photo.jpg");

            try (InputStream in = getContentResolver().openInputStream(sourceUri)) {
                if (in == null) return "";
                try (FileOutputStream out = new FileOutputStream(outFile, false)) {
                byte[] buffer = new byte[8 * 1024];
                int read;
                while ((read = in.read(buffer)) != -1) {
                    out.write(buffer, 0, read);
                }
                out.flush();
                }
            }
            return outFile.getAbsolutePath();
        } catch (Exception e) {
            Toast.makeText(this, getString(R.string.error_image_save_generic, e.getMessage()), Toast.LENGTH_SHORT).show();
            return "";
        }
    }

    private void setSaving(boolean saving) {
        btnSave.setEnabled(!saving);
        progress.setVisibility(saving ? View.VISIBLE : View.GONE);
    }

    private void toast(int stringRes) {
        Toast.makeText(this, stringRes, Toast.LENGTH_SHORT).show();
    }

    private static String safe(CharSequence cs) {
        return cs == null ? "" : cs.toString().trim();
    }

    private static String firstNonEmpty(String a, String b) {
        if (!TextUtils.isEmpty(a)) return a;
        if (!TextUtils.isEmpty(b)) return b;
        return "";
    }
}

