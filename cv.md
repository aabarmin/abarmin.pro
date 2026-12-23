---
layout: default
title: CV
permalink: /cv/
lang: en
translation_url: /ru/cv/
---

<div class="container shell cv">
  <header class="page-hero">
    <p class="eyebrow">Curriculum vitae</p>
    <h1>{{ site.data.cv.profile.name }}</h1>
    <p>{{ site.data.cv.profile.headline }}</p>
    <p class="meta">{{ site.data.cv.profile.location }}</p>
  </header>

  <article>
    <section class="cv-section">
      <h2>Profile</h2>
      <p class="section-copy mb-0">{{ site.data.cv.profile.summary }}</p>
    </section>

    <section class="cv-section">
      <h2>Professional experience</h2>
      {% for employer in site.data.cv.experience %}
        <div class="cv-entry">
          <div class="d-flex justify-content-between flex-wrap">
            <h3>{{ employer.company }}</h3>
            <span class="meta">{{ employer.location }}</span>
          </div>
          {% for position in employer.positions %}
            <div class="mt-3">
              <p class="role mb-0">
                <strong>{{ position.title }}</strong> · {{ position.period }}
              </p>
              <ul>
                {% for item in position.highlights %}
                  <li>{{ item }}</li>
                {% endfor %}
              </ul>
            </div>
          {% endfor %}
        </div>
      {% endfor %}
    </section>

    <section class="cv-section">
      <h2>Skills</h2>
      <ul class="skill-list">
        {% for item in site.data.cv.skills %}
          <li>{{ item }}</li>
        {% endfor %}
      </ul>
    </section>

    <section class="cv-section">
      <h2>Education</h2>
      {% for item in site.data.cv.education %}
        <div class="cv-entry">
          <h3>{{ item.institution }}</h3>
          <p class="role">{{ item.qualification }} · {{ item.period }}</p>
        </div>
      {% endfor %}
    </section>

    <section class="cv-section">
      <h2>Certifications</h2>
      {% for item in site.data.cv.certifications %}
        <div class="cv-entry">
          <h3>{{ item.name }}</h3>
          <p class="role">{{ item.issuer }} · {{ item.year }}</p>
        </div>
      {% endfor %}
    </section>

    <section class="cv-section">
      <h2>Community involvement</h2>
      {% for item in site.data.cv.community %}
        <div class="cv-entry">
          <h3>{{ item.title }}</h3>
          <p class="section-copy">{{ item.description }}</p>
        </div>
      {% endfor %}
    </section>
  </article>
</div>
