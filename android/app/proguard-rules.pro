# TensorFlow Lite - Keep all classes and methods
-keep class org.tensorflow.lite.** { *; }
-dontwarn org.tensorflow.lite.**

# Keep GPU delegate specifically
-keep class org.tensorflow.lite.gpu.** { *; }
-dontwarn org.tensorflow.lite.gpu.**

# Keep annotations
-keep class org.tensorflow.lite.annotations.** { *; }

# Keep reflection-used classes with explicit constructor
-keep @org.tensorflow.lite.annotations.UsedByReflection class * {
    void <init>();
    *;
}

# Prevent any TensorFlow Lite optimization
-keep,allowobfuscation class org.tensorflow.lite.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}