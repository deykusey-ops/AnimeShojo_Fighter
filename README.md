# Anime Shojo Fighters — Prototipo visual V2

Proyecto base para Godot 3.5.3, combate 2D clásico, modo un jugador contra CPU y objetivo Android 5.0+ (API 21).

## Qué incorpora esta versión
- Personajes con ilustraciones de acción recortadas en 8 poses.
- Animaciones de estado: idle, caminar, salto, ataque, ataque fuerte, habilidad, bloqueo y daño.
- Akira: paleta roja/dorada.
- Yuki: variante provisional azul/hielo derivada de la hoja de poses de Akira.
- Escenario nocturno japonés dibujado por código, con luna, pagoda, cerezos y pétalos animados.
- Controles táctiles y teclado para pruebas en PC.
- CPU, barras de vida/energía, temporizador y reinicio.
- Imágenes de referencia visual en `assets/concept_art/`.

## Abrir
1. Descomprime el ZIP.
2. Abre Godot 3.5.3.
3. Importa `project.godot`.
4. Ejecuta con F5.

## Controles de PC
- A / D o flechas: movimiento.
- Espacio: salto.
- J: golpe ligero.
- K: golpe fuerte.
- L: bloquear.
- U: habilidad 1.
- I: habilidad 2.

## Nota sobre el arte
La hoja de Akira es una ilustración generada y dividida en ocho cuadros. La variante de Yuki usa recoloración automática azul/celeste, por lo que debe sustituirse por arte original propio para una versión comercial. Los cuadros son poses individuales, no una animación dibujada cuadro a cuadro perfecta. Se recomienda reemplazarlos por sprites profesionales con licencia adecuada.

## Android 5.0+
Este proyecto usa Godot 3.5.3 y GLES2 como ruta de compatibilidad propuesta. Para crear el APK:
1. Instala plantillas de exportación de Godot 3.5.3.
2. Configura JDK/Android SDK compatibles con esa versión.
3. Crea preset Android.
4. Define package: `com.animeshojo.fighters`.
5. Configura mínimo API 21 y prueba en un dispositivo Android 5.0 real.

La exportación no se ha ejecutado en este entorno: el ZIP es un proyecto fuente, no un APK firmado o probado.

## Limitaciones conocidas
- Prototipo en desarrollo: faltan selección real de personaje, pausa funcional, menú completo, audio, balance final y pruebas en hardware.
- El ataque especial se resuelve con daño por distancia; falta proyectil físico con trayectoria y colisión.
- El sistema de combos y el modo de rondas necesitan una etapa adicional de desarrollo.
