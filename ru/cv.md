---
layout: default
title: Резюме
permalink: /ru/cv/
lang: ru
translation_url: /cv/
scrollspy: true
---

<div class="container shell cv">
  <header class="page-hero">
    <p class="eyebrow">Резюме</p>
    <h1>{{ site.data.cv_ru.profile.name }}</h1>
    <p>{{ site.data.cv_ru.profile.headline }}</p>
    <p class="meta">{{ site.data.cv_ru.profile.location }}</p>
  </header>

  <div class="cv-layout">
    <aside class="cv-timeline" aria-label="Хронология резюме">
      <nav id="cv-timeline">
        <p class="section-label">Хронология</p>
        <ol>
          {% for employer in site.data.cv_ru.experience %}
            {% for position in employer.positions %}
              <li><a href="#{{ position.anchor }}">{{ position.year }}</a></li>
            {% endfor %}
          {% endfor %}
        </ol>
      </nav>
    </aside>

    <article class="cv-content">
      <section class="cv-section">
        <h2>Кратко</h2>
        <ul class="cv-summary">
          {% for item in site.data.cv_ru.profile.summary %}
            <li>{{ item }}</li>
          {% endfor %}
        </ul>
      </section>

      <section class="cv-section">
        <h2>Контакты</h2>
        <ul class="cv-contact-list">
          <li>
            <span>Email</span>
            <a href="mailto:{{ site.data.cv_ru.profile.contact.email }}">{{ site.data.cv_ru.profile.contact.email }}</a>
          </li>
          <li>
            <span>LinkedIn</span>
            <a href="{{ site.data.cv_ru.profile.contact.linkedin }}">{{ site.data.cv_ru.profile.contact.linkedin }}</a>
          </li>
          <li>
            <span>GitHub</span>
            <a href="{{ site.data.cv_ru.profile.contact.github }}">{{ site.data.cv_ru.profile.contact.github }}</a>
          </li>
          <li>
            <span>YouTube</span>
            <a href="{{ site.data.cv_ru.profile.contact.youtube }}">{{ site.data.cv_ru.profile.contact.youtube }}</a>
          </li>
          <li>
            <span>X</span>
            <a href="{{ site.data.cv_ru.profile.contact.x }}">{{ site.data.cv_ru.profile.contact.x }}</a>
          </li>
        </ul>
      </section>

      <section class="cv-section">
        <h2>Образование</h2>
        {% for item in site.data.cv_ru.education %}
          <div class="cv-entry">
            <h3>{{ item.institution }}</h3>
            <p class="role">{{ item.qualification }} · {{ item.period }}</p>
          </div>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Профессиональный опыт</h2>
        {% for employer in site.data.cv_ru.experience %}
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
        <h2>Сертификаты</h2>
      {% for item in site.data.cv_ru.certifications %}
        <div class="cv-entry">
          <h3>{{ item.name }}</h3>
          <p class="role">{{ item.issuer }} · {{ item.year }}</p>
        </div>
      {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Патенты</h2>
        {% for item in site.data.cv_ru.patents %}
          <p class="cv-list-item">{{ item }}</p>
        {% endfor %}
      </section>

      <section class="cv-section">
        <h2>Награды</h2>
        {% for item in site.data.cv_ru.awards %}
          <p class="cv-list-item">{{ item }}</p>
        {% endfor %}
      </section>

      <section class="cv-section">
      {% for item in site.data.cv_ru.community %}
        <div class="cv-entry">
          <h3>{{ item.title }}</h3>
          <p class="section-copy">{{ item.description }}</p>
        </div>
      {% endfor %}
      </section>
    </article>
  </div>
</div>
