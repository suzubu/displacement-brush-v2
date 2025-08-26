# 🖌️ Displacement Brush v2

> A WebGL/Three.js experiment where a brush distorts an image as you move the cursor, creating rippling trails and interactive displacement effects.

---

## 🖼 Preview

![App Preview](media/brush-preview-previous.gif)


---

## ⚙️ Getting Started

These instructions will get your project running locally.

```bash
# 1. Clone the repo
git clone https://github.com/yourname/displacement-brush-v2.git

# 2. Navigate into the project folder
cd displacement-brush-v2

# 3. Install dependencies
npm install

# 4. Run the dev server
npm run dev
```

> Built with:  
> - [Three.js](https://threejs.org/)  
> - [Vite](https://vitejs.dev/)  
> - GLSL shaders (custom fragment + vertex)  

---

## ✨ Features

- 🎨 Interactive brush trail that displaces the background image  
- 🌊 Ripple-like distortion effect following the cursor  
- 🖱️ Smooth fading trails instead of harsh overlays  
- 📐 Responsive fullscreen canvas  

---

## 💡 Dev Notes

- The brush uses an offscreen render target to accumulate trails.  
- A radial gradient or alpha mask texture is used to define the brush shape.  
- The fragment shader samples from the previous frame’s render target, blending in the new brush input.  
- Displacement is achieved by offsetting UV coordinates before sampling the background texture.  

---

## 📚 Inspiration / Credits

Inspired by interactive distortion effects seen on sites like [Henri Heymans](https://henriheymans.com) and creative WebGL experiments.  

References:  
- Three.js examples (shaders, render targets)  
- MDN WebGL docs  

---

## 🧪 Known Issues

- ❌ Performance may drop on low-end GPUs with high resolution.  
- 🖱️ Trails may appear too strong/weak depending on brush texture scaling.  
- 📱 Limited touch/mobile support (cursor logic is desktop-first).  

---

## 🔭 Roadmap / TODO

- [ ] Add touch/multi-touch support  
- [ ] GUI controls for brush size, fade, and distortion strength  
- [ ] Layer multiple brushes with different textures  
- [ ] Add snapshot export or video recording  

---

## 📂 Folder Structure

```bash
displacement-brush-v2/
├── index.html
├── package.json
├── vite.config.js
├── src/
│   ├── main.js
│   ├── shaders/
│   │   ├── fragment.glsl
│   │   └── vertex.glsl
│   └── style.css
├── public/
│   └── media/
│       └── preview.gif
└── README.md
```

---

## 📜 License

MIT — feel free to use and adapt!

---

## 🙋‍♀️ Author

Made with ☕ + 🎧 by [suzubu](https://github.com/suzubu)
