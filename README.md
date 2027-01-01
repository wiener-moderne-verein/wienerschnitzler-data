# wienerschnitzler-data

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.20309135.svg)](https://doi.org/10.5281/zenodo.20309135)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

This repository contains georeferenced data enabling a precise, day-by-day visualization of Arthur Schnitzler's (1862–1931) whereabouts throughout his entire adult life.

Dieses Repository enthält georeferenzierte Daten, die eine taggenaue Darstellung der Aufenthaltsorte von Arthur Schnitzler (1862–1931) während seines gesamten Erwachsenenlebens ermöglichen.

Die Daten werden im Rahmen des Forschungsprojekts „Wiener Schnitzler – Schnitzlers Wien“ (Oktober 2024 bis Februar 2025) erstellt. Das Projekt wird mit einer Förderung der Stadt Wien Kultur unterstützt.

## Branches

* __main__ contains the source data (`input-data/`, `data/indices/`) and the transformation pipeline.
* __data__ contains the generated output data (`data/editions/`). It is recreated as a single commit by the update workflow on every run, so always fetch the latest state from there, e.g. `https://raw.githubusercontent.com/wiener-moderne-verein/wienerschnitzler-data/data/data/editions/...`

## Releases

Running __Update Data from PMB__ automatically creates a release if the data has changed since the last one (changed date stamps alone do not count). Zenodo archives every release permanently; untick the option `release` to update the data without publishing a version.

Releases can also be created by hand with the workflow __Release für Zenodo__ (Actions → Run workflow), for example after changes to the pipeline or the metadata. Do not use the GitHub release form: the workflow combines `main` with the generated files from the `data` branch in one tagged commit, so that the archived version contains source data, pipeline and output. Versions are numbered `YYYY.MM.N`; if left empty, the next free number is used. The option `dry_run` checks everything without publishing.

## XML Data

The repository includes three XML files containing the complete data ('./data/editions/xml'):

* __wienerschnitzler_complete.xml__: This is the main file. It contains an event element for each day, which includes one listPlace element with all the places visited on that day.
* __wienerschnitzler_complete_nested.xml__: Similar to the main file, but with nested structures. For example, the Vienna Ferris Wheel is nested within the Wurstelprater, which is nested within the Prater, which is located in the 2nd district. Only mentioned places are included in the hierarchy; if the Wurstelprater is not explicitly mentioned on a given day, it will not appear in the hierarchy of the Ferris Wheel.
* __wienerschnitzler_distinctPlaces.xml__: This is a transformation listing all places visited by Schnitzler, with the corresponding days as child elements.

In the folder ('./data/indices/') is __listplace.xml__ – an abbreviated version of the file with the same name that can be found in './input-data/'. In the same folder __partOf.xml__ contains information regarding places and the bigger entities they belong to (i.e. Vienna is part of Austria). The file __living-working-in.xml__ collects names of people that lived or worked in a house at a point in time.


## GeoJSON Data

Several derivative files are generated from the XML files above, mostly by referencing coordinates and idno values from the listplace.xml file found in the input-data folder. These files include:

* Day bundles per __year__ in `geojson/days/` (e.g., `days/1888.json`): a JSON object with one GeoJSON FeatureCollection per documented day, keyed by ISO date (`{"1888-01-24": {"type": "FeatureCollection", ...}, ...}`). These replace the former ~19,600 per-day files (`1888-01-24.geojson`).
* Files for each __month__ (e.g., 1903-12.geojson).
* Files for each __year__ (e.g., 1890.geojson).
* Files for each __decade__ from 1871 to 1929 (e.g., 1921-1930.geojson).

* __wienerschnitzler_distinctPlaces.geojson__ see above

All GeoJSON output is minified. Days or periods with fewer than two distinct coordinate pairs contain no LineString feature (a one-point "line" would violate RFC 7946).

## JSON

* __wienerschnitzler_timeline.json__ contains an element for each stay. Adjacent days are combined to a timespan, i.e. "1888-01-01/1888-01-03". the property "type" differentiates
* between larger geographic entitities "p" (country, city, village) vs. "a" for smaller ones (streets, houses, monuments)
* __uebersicht.json__ contains, for each day, the list of places ("places", as a preformatted German string) and a counter ("weight") for the number of distinct places of that day

## CSV

* __complete.csv__ (`./data/editions/csv`) contains one row per place and day: ISO date, name, PMB id, latitude, longitude, type and Wikidata id. Coordinates use a decimal point (`48.21275`).

## Import Data ##

The main source for all the data is PMB – Personen der Moderne Basis, https://pmb.acdh.oeaw.ac.at/ – and more specifically https://pmb.acdh.oeaw.ac.at/media/

Running `python3 fetch-data-from-pmb.py` fetches several files from PMB, immediately transforms them and stores them in `./input-data/`:
* `listplace.xml` (main change: the attribute XML:id is changed from `place__XXXX` to `pmbXXXX`
* `living-working-in.xml`
* `relations.xml`

The latter file relations.xml is used to create the file `partOf.xml`. 

Now several XSL-Transformations have to take place, most of them in this order:

* transform partOf.xml to the cleaner version (i.e. `<item id="142812">
         <contains id="29620"/>
      </item>)`
* transform living-working-in.xml (this is slow as it fetches the names live from the PMB-website). It could be speeded up considerably if one would get the names out of the downloaded files itself but for exactness the slow process is preferable.
* transform relations.xml to wienerschnitzler_complete.xml
* transform wienerschnitzler_complete.xml to wienerschnitzler_complete_nested.xml (This has to be done in 2 steps: first run the transformation on the complete-file, then run the second transformation on the result complete_nested.xml-file)
* transform wienerschnitzler_complete to wienerschnitzler_distinctPlaces
* transform input-data/listplace.xml to data/editions/indices/listplace.xml (this abbreviates the listplace-file but is only up to date if the distinct-places-file was updated before)

## Citation

Martin Anton Müller, Laura Untner: Arthur Schnitzler: Georeferenzierte Aufenthaltsdaten (1862–1931). Zenodo, https://doi.org/10.5281/zenodo.20309135

This DOI always resolves to the latest archived version; each release also has its own DOI on Zenodo.

## License

The contents of this repository are licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
