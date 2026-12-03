import React from "react";

const collections = [
  { name: "Living room", note: "The heart of every home", image: "https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=900&q=85" },
  { name: "Dining", note: "Gather around good design", image: "https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=900&q=85" },
  { name: "Bedroom", note: "A softer place to land", image: "https://images.unsplash.com/photo-1616486029423-aaa4789e8c9a?auto=format&fit=crop&w=900&q=85" },
];

export default function HomePage() {
  return (
    <main className="lux-home">
      <div className="lux-topline">FURNITURE THAT FEELS LIKE HOME <span>✦</span> THOUGHTFULLY CHOSEN, MADE TO LAST</div>
      <header className="lux-header">
        <a className="lux-logo" href="/">FURNITURE<span>OS</span><small>THE ART OF LIVING WELL</small></a>
        <nav><a href="#collections">Collections</a><a href="#craft">Our philosophy</a><a href="#why">Why FurnitureOS</a></nav>
        <a className="lux-owner-link" href="/?owner=1">Shop owner sign in <span>↗</span></a>
      </header>

      <section className="lux-hero">
        <div className="lux-hero-copy">
          <p className="lux-eyebrow">A MORE BEAUTIFUL EVERYDAY</p>
          <h1>Make room<br/>for <em>better living.</em></h1>
          <p className="lux-lede">Discover furniture with character. Timeless silhouettes, warm materials and thoughtful details for the spaces that matter most.</p>
          <a className="lux-cta" href="/shop/sarthak-furniture">Explore the collection <span>↗</span></a>
          <div className="lux-signature"><span>✦</span> Considered design. Everyday comfort.</div>
        </div>
        <div className="lux-hero-visual">
          <div className="lux-hero-photo" role="img" aria-label="Elegant modern living room with warm wood furniture"/>
          <div className="lux-photo-caption">THE WOOD EDITION <span>—</span> 01 / TIMELESS LIVING</div>
          <div className="lux-seal">LIVE<br/>BEAUTIFULLY<br/><b>✦</b></div>
        </div>
      </section>

      <div className="lux-benefits"><span>✦ TIMELESS DESIGN</span><span>✦ WARM NATURAL MATERIALS</span><span>✦ MADE FOR REAL LIFE</span><span>✦ INDEPENDENT FURNITURE SHOPS</span></div>

      <section className="lux-collections" id="collections">
        <div className="lux-section-head"><div><p className="lux-eyebrow">FIND YOUR FEEL</p><h2>Rooms to fall for<span>.</span></h2></div><p>Start with the spaces you love. Find pieces that bring comfort, character and a little more you into every room.</p></div>
        <div className="lux-collection-grid">
          {collections.map((item, index) => <a className="lux-collection-card" href="/shop/sarthak-furniture#collection" key={item.name}>
            <img src={item.image} alt={item.name + " furniture inspiration"}/>
            <span className="lux-card-number">0{index + 1}</span>
            <span className="lux-card-copy"><b>{item.name}</b><small>{item.note}</small></span>
            <span className="lux-card-arrow">↗</span>
          </a>)}
        </div>
      </section>

      <section className="lux-philosophy" id="craft">
        <div className="lux-philosophy-image" role="img" aria-label="Warm wood and natural textures in a thoughtfully designed interior"/>
        <div className="lux-philosophy-copy"><p className="lux-eyebrow">THE FURNITUREOS POINT OF VIEW</p><h2>Good design<br/>never asks<br/><em>for attention.</em></h2><p>It simply makes life feel better. We celebrate honest materials, considered proportions and pieces that earn their place in your home.</p><a href="/shop/sarthak-furniture">Discover the collection <span>↗</span></a></div>
      </section>

      <section className="lux-why" id="why"><p className="lux-eyebrow">THE DETAILS MAKE THE DIFFERENCE</p><h2>Made for living.<br/><em>Loved for longer.</em></h2><div className="lux-why-grid"><article><span>01</span><h3>Character in every grain</h3><p>Natural textures and thoughtful finishes bring warmth to your everyday spaces.</p></article><article><span>02</span><h3>Comfort comes first</h3><p>Beautiful furniture should feel as good to use as it looks in your home.</p></article><article><span>03</span><h3>Find your local shop</h3><p>Explore independent furniture sellers and discover pieces with a story.</p></article></div></section>

      <section className="lux-final"><p className="lux-eyebrow">YOUR NEXT CHAPTER STARTS AT HOME</p><h2>Bring home<br/><em>something beautiful.</em></h2><a className="lux-cta" href="/shop/sarthak-furniture">Shop the collection <span>↗</span></a></section>
      <footer className="lux-footer"><a className="lux-logo" href="/">FURNITURE<span>OS</span><small>THE ART OF LIVING WELL</small></a><p>Thoughtfully chosen for the way you live.</p><a href="/?owner=1">Shop owner sign in ↗</a></footer>
    </main>
  );
}
