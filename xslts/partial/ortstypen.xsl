<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:mam="whatever"
    xmlns:tei="http://www.tei-c.org/ns/1.0" exclude-result-prefixes="#all">
    <!-- Auswertung der PMB-Ortstypen. Ein tei:place enthält:
         desc[@type='entity_type']          Bezeichnung, z. B. "Wohngebäude"
         desc[@type='entity_type_id']       ID des Typs in der PMB, z. B. "36"
         desc[@type='entity_type_geonames'] GeoNames-Code, z. B. "S.HSE" (fehlt bei manchen Typen)
         desc[@type='entity_type_wikidata'] Wikidata-ID (fehlt bei manchen Typen) -->

    <!-- GeoNames-Code oder leerer String -->
    <xsl:function name="mam:ortstyp-geonames" as="xs:string">
        <xsl:param name="place" as="node()?"/>
        <xsl:sequence
            select="normalize-space($place/tei:desc[@type = 'entity_type_geonames'][1])"/>
    </xsl:function>

    <!-- GeoNames-Featureklasse: A = Verwaltungsgebiet, P = besiedelter Ort, H = Gewässer,
         T = Gelände, V = Vegetation, L = Areal, R = Straße/Weg, S = Bauwerk/Einrichtung.
         Typen ohne GeoNames-Code werden über die PMB-ID zugeordnet, alle übrigen sind
         Bauwerke/Einrichtungen. Leerer String, wenn der Ort keinen Typ hat. -->
    <xsl:function name="mam:ortstyp-klasse" as="xs:string">
        <xsl:param name="place" as="node()?"/>
        <xsl:variable name="geonames" select="mam:ortstyp-geonames($place)"/>
        <xsl:variable name="id"
            select="normalize-space($place/tei:desc[@type = 'entity_type_id'][1])"/>
        <xsl:sequence select="
            if ($geonames != '') then substring-before($geonames, '.')
            else if (not($place/tei:desc[@type = 'entity_type'])) then ''
            (: Teil eines Landes, Bezirk, Land :)
            else if ($id = ('13', '25', '38')) then 'A'
            (: Landschaftlicher Punkt, Erhebung, Alm, Naturdenkmal, Mineralmoorlager :)
            else if ($id = ('60', '1636', '4348', '4355', '4387')) then 'T'
            else 'S'"/>
    </xsl:function>

    <!-- Größerer Ort, Land etc. -->
    <xsl:function name="mam:ist-siedlung-oder-gebiet" as="xs:boolean">
        <xsl:param name="place" as="node()?"/>
        <xsl:sequence select="mam:ortstyp-klasse($place) = ('A', 'P')"/>
    </xsl:function>

    <!-- Adressen, Gebäude, Einrichtungen; dazu Park, Vergnügungspark und Hafen, die bei
         GeoNames zur Klasse L gehören -->
    <xsl:function name="mam:ist-adresse-oder-gebaeude" as="xs:boolean">
        <xsl:param name="place" as="node()?"/>
        <xsl:sequence select="
            mam:ortstyp-klasse($place) = ('R', 'S')
            or mam:ortstyp-geonames($place) = ('L.PRK', 'L.AMUS', 'L.PRT')"/>
    </xsl:function>
</xsl:stylesheet>
