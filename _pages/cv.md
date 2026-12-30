---
layout: academic
title: Curriculum Vitae
description: "Education, research experience, selected papers, patents, presentations and professional service by Yuhan Yang, Ph.D. in Civil Engineering."
permalink: /cv/
author_profile: false
redirect_from:
  - /resume
---
<header class="page-heading">
  <div class="heading-row">
    <h1>{{ page.title }}</h1>
    <button class="print" type="button" hidden>
      <svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 9V3h12v6M6 17H3V9h18v8h-3M6 14h12v7H6zM17 11.5h1"/></svg>Print CV
    </button>
  </div>
  <p class="identity">
    <span>{{ site.name }}, Ph.D.</span>
    <a href="mailto:{{ site.author.email }}">{{ site.author.email }}</a>
  </p>
</header>

<nav aria-label="CV sections" class="contents">
  <a href="#education">Education</a>
  <a href="#experience">Research</a>
  <a href="#skills">Skills</a>
  <a href="#publications">Publications</a>
  <a href="#patents">Patents</a>
  <a href="#talks">Talks</a>
  <a href="#service">Service</a>
  <a href="#honors">Honors</a>
</nav>

<section class="cv-block" id="education">
  <div class="section-title"><h2>Education &amp; Training</h2></div>
  <div class="degree">
    <div><h3>Hunan University</h3><span>Sep 2021 – Dec 2026</span></div>
    <p>Ph.D. in Civil Engineering · Changsha, China</p>
    <p>Doctoral advisor · <a href="{{ site.data.cv.advisors.hunan }}">Prof. Chao Zhang</a></p>
  </div>
  <div class="degree" id="joint-doctoral-training">
    <div id="visiting-research"><h3>KAIST</h3><span>Sep 2025 – Mar 2026</span></div>
    <p>Joint Ph.D. Student in Mechanical Engineering · Daejeon, South Korea <a href="{{ '/images/activities/kaist-joint-training.jpg' | relative_url }}" data-view="image" data-caption="KAIST, Daejeon" data-alt="Yuhan Yang at the main entrance to KAIST in Daejeon">Photo</a></p>
    <p>KAIST advisor · <a href="{{ site.data.cv.advisors.kaist }}">Prof. Hyoungsoo Kim</a> · Joint doctoral training funded by the China Scholarship Council (CSC)</p>
    <p>Research topic: Crack suppression in drying colloidal suspensions on slippery substrates.</p>
  </div>
  <div class="degree">
    <div><h3>Hunan University</h3><span>Sep 2017 – Jun 2021</span></div>
    <p>B.S. in Civil Engineering · Changsha, China</p>
    <p>GPA 3.77/4.00 · Ranked 6th of 43</p>
  </div>
</section>

<section class="cv-block" id="experience">
  <div class="section-title"><h2>Research Experience</h2><a href="{{ '/research/' | relative_url }}">Research overview →</a></div>
  <h3>Project leadership</h3>
  <dl class="timeline">
    {% for project in site.data.cv.lead %}
      <div>
        <dt>{{ project.dates }}</dt>
        <dd>{{ project.topic }}{% if project.advisor %}{% assign institution = project.institution | downcase %}, with <a class="collaborator" href="{{ site.data.cv.advisors[institution] }}">{{ project.advisor }}</a> ({{ project.institution }}){% endif %}
          {% if project.paper %}
            {% assign work = site.publications | where: 'record_id', project.paper | first %}
            <a href="{{ work.url | relative_url }}">Paper{% unless work.status == 'published' %} {{ work.status | replace: '_', ' ' }}{% endunless %}</a>
          {% endif %}
          {% for asset in project.media %}
            <a href="{{ asset.url | relative_url | replace: ' ', '%20' }}"{% if asset.kind %} data-view="{{ asset.kind }}" data-caption="{{ project.topic | escape }}"{% endif %}>{{ asset.label }}</a>
          {% endfor %}
          {% if project.patent %}<a href="https://patents.google.com/patent/{{ project.patent }}/en">Patent</a>{% endif %}
        </dd>
      </div>
    {% endfor %}
  </dl>
  <h3>Collaborative projects</h3>
  <dl class="timeline">
    {% for item in site.data.cv.collaborative %}
      <div>
        <dt>{{ item.dates }}</dt>
        <dd>{{ item.topic }}{% if item.collaborator %}, with <a class="collaborator" href="{{ item.profile }}">{{ item.collaborator }}</a>{% if item.institution %} ({{ item.institution }}){% endif %}{% endif %}</dd>
      </div>
    {% endfor %}
  </dl>
</section>

<section class="cv-block" id="skills">
  <div class="section-title"><h2>Research Skills</h2></div>
  <dl class="timeline">
    {% for group in site.data.home-expertise %}
      <div><dt>{{ group.title }}</dt><dd>{{ group.skills | join: ' · ' }}</dd></div>
    {% endfor %}
  </dl>
</section>

<section class="cv-block" id="publications">
  <div class="section-title"><h2>Selected Publications</h2><a href="{{ '/publications/' | relative_url }}">All publications →</a></div>
  {% assign selected = site.data.featured-research | where: 'selected_for_cv', true %}
  {% for feature in selected %}
    {% assign work = site.publications | where: 'record_id', feature.publication_id | first %}
    <p class="reference">{% include publication-citation.html paper=work %}</p>
  {% endfor %}
  <p class="note">* Corresponding author</p>
</section>

<section class="cv-block" id="patents">
  <div class="section-title"><h2>Patents</h2></div>
  <dl class="timeline">
    <div><dt>Jun 2024</dt><dd>Apparatus for measuring soil fracture toughness at different water contents. <span>CN118090432B · Zhang, <strong>Yang</strong>, Chen</span></dd></div>
    <div><dt>Nov 2022</dt><dd>Risk and soil type identification for autonomous excavators. <span>CN113065388B · Zhang, <strong>Yang</strong>, et al.</span></dd></div>
  </dl>
</section>

<section class="cv-block" id="talks">
  <div class="section-title"><h2>Conference Presentations</h2></div>
  {% assign talks = site.data.home-activities.cards | where: 'type', 'Conference Presentation' | sort: 'start' | reverse %}
  <dl class="timeline">
    {% for talk in talks %}
      <div>
        <dt>{{ talk.date }}</dt>
        <dd><strong>{{ talk.title | escape }}</strong> · {{ talk.location }}<br>
          {% if talk.poster %}<a class="poster" href="{{ talk.poster | relative_url }}">Poster</a> · {{ talk.description | remove_first: 'Poster · ' | escape }}{% else %}{{ talk.description | escape }}{% endif %}
          {% if talk.image %}<a href="{{ talk.image | relative_url | replace: ' ', '%20' }}" data-view="image" data-caption="{{ talk.title | escape }} · {{ talk.location | escape }}" data-alt="{{ talk.image_alt | escape }}">{{ talk.media_label | default: 'Photo' }}</a>{% endif %}
        </dd>
      </div>
    {% endfor %}
  </dl>
</section>

<section class="cv-block" id="service">
  <div class="section-title"><h2>Professional Service</h2></div>
  <dl class="timeline">
    {% for item in site.data.cv.service %}
      <div>
        <dt>{{ item.dates }}</dt>
        <dd><strong>{{ item.role | escape }}</strong> · <a href="{{ item.url }}">{{ item.organization | escape }}</a></dd>
      </div>
    {% endfor %}
  </dl>
</section>

<section class="cv-block" id="honors">
  <div class="section-title"><h2>Honors &amp; Awards</h2></div>
  <dl class="timeline">
    {% for award in site.data.cv.honors %}
      <div><dt>{{ award.date }}</dt><dd>{{ award.title }}{% if award.announcement %} <a href="{{ award.announcement }}">Announcement</a>{% endif %}</dd></div>
    {% endfor %}
  </dl>
</section>
