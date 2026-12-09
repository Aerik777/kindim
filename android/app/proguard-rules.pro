# google_mlkit_text_recognition references every script's recognizer, but
# Kindim only bundles Latin (default) and Devanagari. Ignore the others.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
