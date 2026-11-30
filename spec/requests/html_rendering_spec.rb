# frozen_string_literal: true

require 'spec_helper'

# Spot checks that the bundled XSLT stylesheet renders OAI responses as HTML.
# The stylesheet is applied with Nokogiri (libxslt) rather than a browser,
# because Chrome 158+ no longer supports XSLT.
describe 'HTML rendering via oai2.xsl' do
  let(:stylesheet) do
    Nokogiri::XSLT(File.read(BlacklightOaiProvider::Engine.root.join('app/assets/stylesheets/blacklight_oai_provider/oai2.xsl')))
  end

  def rendered(path)
    get path
    expect(response.body).to include('<?xml-stylesheet type="text/xsl"')
    Capybara.string(stylesheet.transform(Nokogiri::XML(response.body)).to_html)
  end

  it "root page" do
    expect(rendered('/catalog/oai')).to have_content 'not a legal OAI-PMH verb'
  end

  it "identify page" do
    expect(rendered('/catalog/oai?verb=Identify')).to have_xpath('//td[text()="Earliest Datestamp"]/parent::*/td[@class="value"]', text: '2014-02-03T18:42:53Z')
  end

  it "lists records" do
    expect(rendered('/catalog/oai?verb=ListRecords&metadataPrefix=oai_dc')).to have_content('OAI Record: oai:test:00282214')
  end

  it "document page" do
    expect(rendered('/catalog/oai?verb=GetRecord&identifier=oai:test:00282214&metadataPrefix=oai_dc')).to have_xpath('//td[text()="Title"]/parent::*/td[@class="value"]', text: "Fikr-i Aya\u0304z")
  end

  it "lists verb on page" do
    expect(rendered('/catalog/oai?verb=Identify')).to have_content('Request was of type Identify.')
  end

  it "lists metadata formats for record" do
    expect(rendered('/catalog/oai?verb=ListMetadataFormats&identifier=oai:test:00282214')).to have_content('This is a list of metadata formats available for the record "oai:test:00282214"')
  end
end
