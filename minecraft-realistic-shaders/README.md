# Realistic Vision Shaders

Реалистичный шейдер-пак для **Minecraft Java Edition 26.2**.

## Возможности

- Мягкие PCF-тени с bias и адаптивным размером shadow map.
- Анимированная вода с fresnel-отражением неба и солнечными бликами.
- Procedural небо с дневным/ночным градиентом, солнцем и звёздами.
- Lightmap-освещение, ambient, солнечный и точечный свет.
- Облака, лёгкий bloom, tone mapping, vignette и подводный tint.

## Установка

1. Установите **Iris** (Fabric/NeoForge) или **OptiFine** для Java Edition 26.2.
2. Запакуйте папку `minecraft-realistic-shaders` в ZIP.
3. Положите ZIP в `.minecraft/shaderpacks`.
4. Откройте видеонастройки Minecraft, включите шейдеры и выберите **Realistic Vision**.

## Настройка производительности

Файл `shaders.properties` содержит:

- `shadowMapResolution=2048` — качество теней;
- `shadowDistance=128.0` — дистанция теней.

Для слабых GPU начните со значений `1024` и `64.0`.
