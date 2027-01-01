---
layout: default
title: CV
permalink: /cv/
lang: en
translation_url: /ru/cv/
scrollspy: true
---

<div class="container shell cv">
  <header class="page-hero">
    <p class="eyebrow">Curriculum vitae</p>
    <h1>{{ site.data.cv_en.profile.name }}</h1>
    <p>{{ site.data.cv_en.profile.headline }}</p>
  </header>

  <div class="cv-layout">
    <aside class="cv-timeline" aria-label="CV timeline">
      <nav id="cv-timeline">
        <p class="section-label">Timeline</p>
        <ol>
          {% for employer in site.data.cv_en.experience %}
            {% for position in employer.positions %}
              <li>
                <a href="#{{ position.anchor }}">{{ position.year }}</a>
              </li>
            {% endfor %}
          {% endfor %}
        </ol>
      </nav>
    </aside>

    <article class="cv-content">
      <section class="cv-section">
        <h2>Summary</h2>
        <ul class="cv-summary">
          {% for item in site.data.cv_en.profile.summary %}
            <li>{{ item }}</li>
          {% endfor %}
        </ul>
      </section>

      <section class="cv-section">
        <h2>Contacts</h2>
        <ul class="cv-contact-list">
          <li>
            <span>Email</span>
            <a href="mailto:{{ site.data.cv_en.profile.contact.email }}">{{ site.data.cv_en.profile.contact.email }}</a>
          </li>
          <li>
            <span>LinkedIn</span>
            <a href="{{ site.data.cv_en.profile.contact.linkedin }}">{{ site.data.cv_en.profile.contact.linkedin }}</a>
          </li>
          <li>
            <span>GitHub</span>
            <a href="{{ site.data.cv_en.profile.contact.github }}">{{ site.data.cv_en.profile.contact.github }}</a>
          </li>
          <li>
            <span>YouTube</span>
            <a href="{{ site.data.cv_en.profile.contact.youtube }}">{{ site.data.cv_en.profile.contact.youtube }}</a>
          </li>
          <li>
            <span>X</span>
            <a href="{{ site.data.cv_en.profile.contact.x }}">{{ site.data.cv_en.profile.contact.x }}</a>
          </li>
        </ul>
      </section>

      <section class="cv-section">
        <h2>Education</h2>
        {% for item in site.data.cv_en.education %}
          <div class="cv-entry">
            <h3>{{ item.institution }}</h3>
            <p class="role">{{ item.qualification }} · {{ item.period }}</p>
          </div>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Professional experience</h2>
        {% for employer in site.data.cv_en.experience %}
          <div class="cv-entry">
            <div class="d-flex justify-content-between flex-wrap">
              <h3>{{ employer.company }}</h3>
              <span class="meta">{{ employer.location }}</span>
            </div>
            {% for position in employer.positions %}
              <div class="mt-3" id="{{ position.anchor }}">
                <p class="role mb-0">
                  <strong>{{ position.title }}</strong> · {{ position.period }}
                </p>
                {% if position.area %}<p class="meta">{{ position.area }}</p>{% endif %}
                <ul>
                  {% for item in position.highlights %}
                    <li>{{ item }}</li>
                  {% endfor %}
                </ul>
                {% if position.projects %}
                  {% for project in position.projects %}
                    <h4>{{ project.name }}</h4>
                    <ul>
                      {% for item in project.highlights %}
                        <li>{{ item }}</li>
                      {% endfor %}
                    </ul>
                  {% endfor %}
                {% endif %}
              </div>
            {% endfor %}
          </div>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Certifications</h2>
        {% for item in site.data.cv_en.certifications %}
          <div class="cv-entry">
            <h3>{{ item.name }}</h3>
            <p class="role">{{ item.issuer }} · {{ item.year }}</p>
          </div>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Patents</h2>
        {% for item in site.data.cv_en.patents %}
          <p class="cv-list-item">{{ item }}</p>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Honours and awards</h2>
        {% for item in site.data.cv_en.awards %}
          <p class="cv-list-item">{{ item }}</p>
        {% endfor %}
      </section>
    </article>
  </div>
</div>
