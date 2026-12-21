# Memoria de fuego

Juego histórico 2D (Godot 4) sobre la guerra civil de El Salvador. Aprendés historia al vivirla: caminar, hablar, decidir, disparar o huir.

Documentación de diseño: carpeta `docs/` (GDD, beat sheet, combate, cuaderno).

## Cómo jugar el prototipo

1. Instalá [Godot 4.3+](https://godotengine.org/download).
2. En el editor: **Import** → esta carpeta (`Game History`) → Open.
3. F5 (Play). La escena principal es `scenes/main.tscn`.

### Controles

| Tecla | Acción |
|---|---|
| WASD / flechas | Mover |
| Shift | Correr (más ruido) |
| E | Hablar / leer / radio |
| Clic izquierdo | Disparar (6 balas) |
| N | Cuaderno |

## Campaña por años

Cada año es un mapa y un set de misiones (panel derecha). Completalas, volvé a cubierto, respondé 2 preguntas y pasás al siguiente año.

| Año | Título | Qué aprendés |
|---|---|---|
| 1979 | Antes | Polarización, hecho vs rumor |
| 1980 | El corte | Romero, 24 mar (la noticia, no el crimen) |
| 1981 | El cantón | Desplazamiento; huir cuenta |
| 1984 | La ciudad | Toque de queda, retenes |
| 1989 | La ofensiva | Guerra en la capital |
| 1992 | La mesa | Chapultepec; sobrevivir no es ganar |

El Cuaderno (N) se acumula entre años.

### Qué hay en la cuadra

- Casa de Elena (norte, zona segura)
- Pulpería de Doña Rosa (vendas, rumores)
- Don Chepe (misión: ayudarlo)
- Teresita
- Retén al oeste (patrulla; huir a un interior cuenta)
- Radio y aviso de toque de queda (fichas)

Dos cierres: ayudaste a Chepe o no. Después, tres preguntas suaves.

## Publicar en una página web

Sí: Godot exporta a HTML5 y se juega en el navegador (Chrome, Edge, Firefox).

### 1. Plantillas de export (una sola vez)

En Godot: **Editor → Manage Export Templates… → Download and Install** (la versión debe coincidir con tu Godot, vos tenés 4.8).

### 2. Exportar

1. **Project → Export…**
2. Elegí el preset **Web** (ya está en este proyecto).
3. **Export Project** → guardá como `build/web/index.html` (creá la carpeta `build/web` si no existe).
4. El hilo (threads) va **apagado** a propósito, para que se pueda subir a itch.io o GitHub Pages sin headers raros.

No abras `index.html` con doble clic. El navegador bloquea el juego si no hay un servidor.

### 3. Probar en tu PC

En PowerShell, desde la carpeta del proyecto:

```powershell
cd "c:\Users\JDK\Documents\Game History\build\web"
python -m http.server 8080
```

O: `powershell -File deploy\servir.ps1`

Luego abrí [http://127.0.0.1:8080](http://127.0.0.1:8080).

### 4. Subirlo a internet (lo más fácil)

**itch.io (recomendado)**  
1. Creá un juego en [itch.io](https://itch.io).  
2. Kind of project: **HTML**.  
3. Subí un ZIP de **todo** lo que hay en `build/web` (index.html, `.wasm`, `.pck`, etc.).  
4. This file will be played in the browser → marcá **This file will be played in the browser**.  
5. Viewport: 1280×720.

**GitHub Pages**  
El repo [alex1426/History-Game](https://github.com/alex1426/History-Game) publica `build/web` con Actions. Jugar: [https://alex1426.github.io/History-Game/](https://alex1426.github.io/History-Game/)

Si más adelante activás threads, copiá también [`deploy/_headers`](deploy/_headers) (COOP/COEP). Con threads apagados no hace falta.

### Exportar para Windows (opcional)

En **Project → Export…** agregá **Windows Desktop** y exportá un `.exe`. Eso no es página web: es un instalable para PC.

## Tono

No es un shooter de “ganar la guerra”. Las masacres históricas no se juegan como oleadas. Romero (1980) está en el GDD como capítulo de **noticia**, no de asesinato jugable.
