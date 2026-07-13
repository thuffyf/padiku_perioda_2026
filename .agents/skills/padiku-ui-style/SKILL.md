---
name: padiku-ui-style
description: Enforces the designated UI style for the Padiku application, including specific input field decorations and gradient animated buttons based on the user's preferred design reference.
---

# Padiku UI Style Guidelines

When working on UI components in the Padiku Flutter app, adhere strictly to the following styling conventions:

## 1. Input Fields (TextFormField)
- **Background**: Filled with a light neutral color (e.g., `Colors.grey.shade50` or `#F8F9FA`).
- **Border**: `OutlineInputBorder` with `borderRadius: BorderRadius.circular(16)`.
- **Border Colors**:
  - `enabledBorder`: Light gray (`#E5E7EB` or `Colors.grey.shade200`), width: 1.5
  - `focusedBorder`: Primary Green (`AppColors.riceGreen`), width: 1.8
  - `errorBorder` / `focusedErrorBorder`: Red (`AppColors.errorColor`), width: 1.5 to 1.8
- **Padding**: `contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18)`.
- **Text Style**: Use **Poppins** (`GoogleFonts.poppins`) globally as the primary application font. For input fields, use font weight `w500` for input text and `w600` for labels above fields.

## 2. Buttons (Primary Call to Action)
- **Gradient Background**: Primary buttons must use a `LinearGradient` (e.g., from `AppColors.riceGreen` to a slightly lighter or darker green).
- **Shape**: `BorderRadius.circular(16)`.
- **Shadow**: A soft drop shadow using the primary color with 0.3 opacity, `blurRadius: 20`, and `offset: Offset(0, 8)`.
- **Interaction (Micro-animation)**: Wrap the button in an animated scale effect (e.g., scaling down to 0.96 on tap down, and bouncing back on tap up).
- **Height**: Minimum height of 60.
- **Label**: Bold white text, centered, often accompanied by an icon (e.g., `Icons.arrow_forward_rounded`).

## 3. General Colors
- Always map to the existing `AppColors` when possible, primarily using `AppColors.riceGreen` as the brand color.
- If specific color tokens (like `primary500`, `neutral50`, etc.) are provided in the reference, adapt them to the project's theme.

## 4. Error Banners
- Form-level errors should be displayed in a dedicated `_ErrorBanner` at the top of the form instead of, or in addition to, field-level validation borders.
- The banner should have a red-tinted background (e.g., `#FEF2F2`) with a solid red border and an error icon.
