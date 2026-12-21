# Beat sheet — prototipo y capítulo 1 (Romero)

## Vertical slice: “Toque de queda” (cap. 3, ~1984)

**Objetivo de diseño:** en 8–12 minutos el jugador camina, habla, decide, dispara o huye, y se lleva tres fichas al Cuaderno.

**Mapa:** una cuadra en un barrio popular de San Salvador. Norte: casa de Elena. Este: pulpería de Doña Rosa. Sur: callejón y casa del vecino Don Chepe. Oeste: retén (luz, barrera). Centro: calle oscura.

### Beats

1. **Despertar / salida.** Texto: *“Nueve y pico. Toque de queda. Si te agarran en la calle, no hay explicación que valga.”* Controles: WASD, E hablar, clic disparar, N cuaderno, Shift correr.
2. **Doña Rosa (pulpería, reja medio abajo).** Rumores de “operativos”. Si comprás (o pedís) una vela, desbloqueás ficha *Toque de queda*. Opción: creer su rumor o anotarlo como rumor.
3. **Radio en la acera (objeto).** Fragmento de noticiero oficial vs. lo que dice un vecino. Ficha *Propaganda y radio*.
4. **Don Chepe (casa al sur).** Herido, pide que le llevés vendas de Rosa **o** que lo acompañés al callejón. Ayudarlo marca `helped_neighbor = true`.
5. **El retén (oeste).** Patrulla. Si te acercás de día/noche sin motivo: diálogo tenso. Si corrés o disparás, combate corto. **Huir a casa o a la pulpería cuenta como éxito.**
6. **Crisis.** Al volver con (o sin) Chepe, un disparo lejano. Un guardia entra a la cuadra. Opción: esconderse, asustar con un tiro, atravesar al callejón.
7. **Cierre A — Ayudaste.** Chepe vive. Ficha extra *Red de vecinos*. Texto: no sos un ejército; sos gente que se cuida.
8. **Cierre B — No ayudaste.** La casa de Chepe queda a oscuras. El Cuaderno anota un silencio. El juego no te llama cobarde: te muestra el costo.

### NPCs del prototipo

| NPC | Quiere | Da |
|---|---|---|
| Doña Rosa | Cerrar y no meterse | Vendas, rumor, ficha toque de queda |
| Don Chepe | No desangrarse | Misión, gratitud, ficha redes |
| Teresita (niña en el portal) | Que su mamá vuelva del trabajo | Testimonio infantil, miedo |
| Sargento del retén | Controlar la calle | Conflicto; no es “jefe de nivel” |

### Decisiones que el código guarda

- `talked_rosa`, `got_bandages`, `helped_chepe`, `fired_weapon`, `fled`, `killed_civilian` (rompe el tono: final oscuro).

### Tres fichas del slice

1. Toque de queda (hecho documentado)
2. Retenes urbanos (hecho)
3. Rumores de operativo (testimonio / rumor) — se vuelve hecho si contrastás con la radio

---

## Capítulo 1 — “El corte” (24 de marzo de 1980)

**No se juega el asesinato.** Se juega el día en que la noticia parte el país.

**Lugar:** parroquia / hospital de campaña improvisado (inspirado en el entorno de Divina Providencia, sin recrear el crimen como set de acción).

### Beats

1. Mañana: Elena lleva un recado. Conversaciones sobre la homilía del domingo (“en nombre de Dios, cese la represión”).
2. Objeto: grabadora / periódico. Ficha *Monseñor Óscar Arnulfo Romero*.
3. Mediodía: se corre la voz. Nadie dispara en pantalla. Campanas, gente en la calle, silencio.
4. Decisión: ir a la catedral / quedarte a cuidar heridos / llevar la noticia a la tía. Tres rutas, mismo hecho histórico.
5. Cierre didáctico: 24 mar 1980; funeral masivo; el país ya no vuelve a ser el de “antes”. Preguntas suaves: ¿quién era Romero? ¿por qué su muerte cambia el tablero? ¿qué distingue un hecho de un rumor de cantina?

### Límites

- El homicidio no es un QTE ni un sniper level.
- Ningún bando se presenta como piel jugable de “misión cumplida”.
