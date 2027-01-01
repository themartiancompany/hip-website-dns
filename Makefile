# SPDX-License-Identifier: AGPL-3.0

#    -----------------------------------------------------
#    Copyright © 2024, 2025, 2026  Pellegrino Prevete
#
#    All rights reserved
#    -----------------------------------------------------
#
#    This program is free software: you can redistribute
#    it and/or modify it under the terms of the
#    GNU Affero General Public License as published by
#    the Free Software Foundation, either version 3 of
#    the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it
#    will be useful, but WITHOUT ANY WARRANTY;
#    without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#    See the GNU Affero General Public License for
#    more details.
#
#    You should have received a copy of the
#    GNU Affero General Public License
#    along with this program.
#    If not, see <https://www.gnu.org/licenses/>.

SHELL ?= bash
_VERSION ?= 0.0.0
_PROJECT=hip
_GHPAGES_CUSTOM_DOMAIN ?= true
_DOMAIN_ROOT ?= humaninstrumentalityproject.org
_DOMAIN ?= $(_DOMAIN_ROOT)
_DATA_TYPE ?= dns
_DATA_DOMAIN ?= ur.data.$(_DOMAIN_ROOT)
_GITHUB_NS ?= themartiancompany
_GHPAGES_PREFIX ?= $(_GITHUB_NS)
_GITHUB_PROJECT_NAME=$(_GHPAGES_PREFIX).github.io
_GHPAGES_HTTP_URL ?= https://$(_GHPAGES_PREFIX).github.io/$(_PROJECT)-website-$(_DATA_TYPE)
_GHPAGES_DATA_HTTP_URL ?= https://$(_GHPAGES_PREFIX).github.io/$(_PROJECT)-data
_HTTP_URL ?= https://$(_DATA_TYPE).$(_DOMAIN)
_DATA_HTTP_URL ?= https://$(_DATA_DOMAIN)
HTML_GENERATOR ?= pandoc
PREFIX ?= /usr/local
DOC_DIR=$(DESTDIR)$(PREFIX)/share/doc/$(_PROJECT)
DATA_DIR=$(DESTDIR)$(PREFIX)/share/$(_PROJECT)
MAN_DIR?=$(DESTDIR)$(PREFIX)/share/man
BUILD_DIR=build

MD_FILES=\
  $(wildcard \
      *.md)
RST_FILES=\
  $(wildcard \
      *.rst)

_INSTALL_FILE=\
  install \
    -vDm644
_INSTALL_DIR=\
  install \
    -vdm755
_INSTALL_EXE=\
  install \
    -vDm755
_MAKE_EXE=\
  chmod \
    755
_MAKE_LINK=\
  ln \
    -sv

all: build-html

install: install-source install-html

build-html:

	mkdir \
	  -p \
	  "$(BUILD_DIR)"
	sed \
	  "s/insert.version.here/$(_VERSION)/g" \
	  "variables.rst" > \
	  "$(BUILD_DIR)/variables.rst"; \
	_HTTP_URL="$(_HTTP_URL)"; \
	_DATA_HTTP_URL="$(_DATA_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "false" ]]; then \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	  _DATA_HTTP_URL="$(_GHPAGES_DATA_HTTP_URL)"; \
	fi; \
	sed \
	  "s|insert.domain.here|$${_HTTP_URL}|g" \
	  -i \
	  "$(BUILD_DIR)/variables.rst"; \
	sed \
	  "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	  -i \
	  "$(BUILD_DIR)/variables.rst"; \
	cp \
	  -r \
	  "COPYING" \
	  $(MD_FILES) \
	  $(RST_FILES) \
	  *".html" \
	  *".tags" \
	  *".zone" \
	  "$(BUILD_DIR)"; \
	for _file \
	  in *".zone"; do \
	  _msg=( \
	    "Processing '$${_file}'." \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  _zone="$$( \
	    cat \
	      "$${_file}")"; \
	  _zone_file_name="$${_file%.*}"; \
	  cp \
	    "zone.start.rst" \
	    "$(BUILD_DIR)/$${_zone_file_name}.zone.rst"; \
          IFS=$$'\n' \
	    readarray \
	      -t \
	       "_zone_array" <<< \
	       "$${_zone}"; \
	  for _line in "$${_zone_array[@]}"; do \
	    echo \
	      "  $${_line}" >> \
	      "$(BUILD_DIR)/$${_zone_file_name}.zone.rst"; \
	  done; \
	  cat \
	    "zone.end.rst" >> \
	    "$(BUILD_DIR)/$${_zone_file_name}.zone.rst"; \
	done; \
	for _file \
	  in "favicon.html" \
	     *"tags.html" \
	     *".rst" \
	     *".md"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "$(BUILD_DIR)/$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "$(BUILD_DIR)/$${_file}"; \
	done; \
	rm \
	  -v \
	  "$(BUILD_DIR)/zone.start.rst" \
	  "$(BUILD_DIR)/zone.end.rst"; \
	make \
	  build-html-md-$(HTML_GENERATOR); \
	make \
	  build-html-rst-$(HTML_GENERATOR); \
	cp \
	  "$(BUILD_DIR)/README.html" \
	  "$(BUILD_DIR)/index.html"; \
	rm \
	  -vf \
	  "$(BUILD_DIR)/favicon.html" \
	  "$(BUILD_DIR)/google-site-verification.html" \
	  "$(BUILD_DIR)/"*".tags.html" \
	  "$(BUILD_DIR)/"*".tags" \
	  "$(BUILD_DIR)/dark-mode.html" \
	  "$(BUILD_DIR)/style.html" \
	  "$(BUILD_DIR)/"*.md;
	  # "$(BUILD_DIR)/"*.rst;

build-html-md-docutils:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.md}.html"; \
	done

build-html-md-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  cat \
	    "$${PWD}/$${_file%.md}.tags" \
	    "$${PWD}/$${_file}" > \
	    "$${PWD}/$${_file%.md}.web.md"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file%.md}.web.md" \
	    -H \
	      "$${PWD}/$${_file%.md}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -H \
	      "style.html" \
	    -H \
	      "favicon.html" \
	    -V \
	      title:"" \
	    -o \
	      "$${PWD}/$${_file%.md}.html"; \
	done

build-html-rst-pandoc:

	cd \
	  "$(BUILD_DIR)"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file}" \
	    -H \
	      "$${PWD}/$${_file%.rst}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -H \
	      "favicon.html" \
	    -H \
	      "style.html" \
	    -o \
	      "$${PWD}/$${_file%.rst}.html"; \
	done; \
	ls -lsh; \
	for _file in "$$(ls *".zone.rst")"; do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  _file_name="$( \
	    basename \
	      "$${_file}")"; \
	  echo \
	    "$${_msg[*]}"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file}" \
	    -H \
	      "$${PWD}/$${_file%.rst}.tags.html" \
	    -H \
	      "favicon.html" \
	    -H \
	      "dark-mode.html" \
	    -H \
	      "style.html" \
	    -o \
	      "$${PWD}/$${_file%.rst}.html"; \
	rm \
	  -vf \
	  "$${PWD}/$${_file%.rst}.temp.html"; \
	done

build-gh-pages:

	git \
	  clone \
	    "https://github.com/$(_GITHUB_NS)/$(_PROJECT)-website-$(_DATA_TYPE)" \
	    --branch \
	      "gh-pages" \
	    "$(BUILD_DIR)" || \
	true; \
	git \
	  init \
	    "$(BUILD_DIR)" \
	    --initial-branch \
	      "gh-pages" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  remote \
	    add \
	      "origin-$(_GITHUB_NS)" \
	      "https://github.com/$(_GITHUB_NS)/$(_PROJECT)-website-$(_DATA_TYPE)" || \
	true; \
	git \
	  -C \
	    "$(BUILD_DIR)" \
	  pull \
	    "origin-$(_GITHUB_NS)" \
	      "gh-pages" || \
	true; \
	make \
	  build-html; \
	make \
	  build-sitemap; \
	cd \
	  "$(BUILD_DIR)"; \
	git \
	  add \
	    "COPYING" \
	    *".html" \
	    *".xml"; \
	    *".zone"; \
	git \
 	  commit \
	    -a \
	    -S \
	    -m \
	    "Build HTML pages."

build-sitemap:

	echo \
	  "Building 'sitemap.xml'."; \
	cd \
	  "$(BUILD_DIR)"; \
	echo \
	  '<?xml version="1.0" encoding="UTF-8"?>' > \
	  "sitemap.xml"; \
	echo \
	  '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' >> \
	  "sitemap.xml"; \
	ls \
	  -lsh; \
	for *".html"; do \
          find \
	    "$${PWD}" \
	    -type \
	      "f" \
	    -name \
	      "*.html" | \
	    while \
	      read \
	        -r \
	        "_file"; do \
              _rel_path="$( \
	        basename \
	          "$${_file}")"; \
              _rel_path="$${_rel_path%/index.html}"; \
              if [[ -z "$${_rel_path}" ]]; then \
	        _rel_path="/"; \
	      fi; \
    	      _lastmod="$$( \
	        date \
	          -r \
	          "$${_file}" \
	          +"%Y-%m-%d")"; \
    	      echo \
	        "  <url>" >> \
	        "sitemap.xml"; \
    	      echo \
	        "    <loc>$(_HTTP_URL)$${_rel_path}</loc>" >> \
	        "sitemap.xml"; \
    	      echo \
	        "    <lastmod>$${_lastmod}</lastmod>" >> \
	        "sitemap.xml"; \
    	      echo \
	        "  </url>" >> \
		"sitemap.xml"; \
	    done; \
	done; \
	echo \
	  '</urlset>' >> \
	  "sitemap.xml"; \
	echo \
	  "Generated 'sitemap.xml' successfully."	

install-source:

	$(INSTALL_FILE) \
	  $(MD_FILES) \
	  $(RST_FILES) \
	  -t \
	  $(DOC_DIR)

publish: publish-gh-pages

publish-gh-pages:

	make \
	  "build-gh-pages"; \
	cd \
	  "$(BUILD_DIR)"; \
	git \
	  push \
	    "origin-$(_GITHUB_NS)" \
	    "gh-pages"

uninstall: uninstall-man

uninstall-man:

	for _file in $(MAN_FILES); do \
	  rm \
	    -vrf \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

_PHONY_TARGETS=\
  build-gh-pages \
  build-html \
  build-html-md-docutils \
  build-html-md-pandoc \
  build-html-rst-docutils \
  build-html-rst-pandoc \
  build-sitemap \
  install \
  install-doc \
  install-man \
  publish \
  publish-gh-pages \
  uninstall \
  uninstall-man

.PHONY: $(_PHONY_TARGETS)
