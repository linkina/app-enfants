# Lecture de la page de dictée (ML Kit) : seule l'écriture latine est incluse.
# Les autres écritures (chinois, japonais, coréen, devanagari) ne sont pas
# utilisées : on dit à R8 de ne pas les chercher.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
