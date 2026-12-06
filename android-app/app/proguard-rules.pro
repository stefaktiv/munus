# kotlinx.serialization: Serializer der Modellklassen behalten
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.**
-keepclassmembers class org.munus.anmeldung.logik.** {
    *** Companion;
    kotlinx.serialization.KSerializer serializer(...);
}
-keep,includedescriptorclasses class org.munus.anmeldung.logik.**$$serializer { *; }
