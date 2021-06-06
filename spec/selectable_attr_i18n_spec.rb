# -*- coding: utf-8 -*-
require File.expand_path('spec_helper', File.dirname(__FILE__))

require 'i18n'

describe SelectableAttr::AkmEnum do

  before(:all) do
    I18n.config.available_locales = [:en, :ja]
    @default_locale_backup = I18n.default_locale
    @locale_backup = I18n.locale
  end

  after(:all) do
    I18n.locale = @locale_backup
    I18n.default_locale = @default_locale_backup
  end

  before(:each) do
    I18n.backend = I18n::Backend::Simple.new
    I18n.backend.store_translations :en, 'selectable_attrs' => {'enum1' => {
        'entry1' => 'entry one',
        'entry2' => 'entry two',
        'entry3' => 'entry three'
      } }
    I18n.backend.store_translations :ja, 'selectable_attrs' => {'enum1' => {
        'entry1' => 'エントリ壱',
        'entry2' => 'エントリ弐',
        'entry3' => 'エントリ参'
      } }
  end

  EnumI18n1 = SelectableAttr::AkmEnum.new do
    i18n_scope(:selectable_attrs, :enum1)
    entry 1, :entry1, "エントリ1"
    entry 2, :entry2, "エントリ2"
    entry 3, :entry3, "エントリ3"
  end

  it 'test_enum1_i18n' do
    I18n.locale = :en
    expect(EnumI18n1.name_by_key(:entry1)).to eq("entry one")
    expect(EnumI18n1.name_by_key(:entry2)).to eq("entry two")
    expect(EnumI18n1.name_by_key(:entry3)).to eq("entry three")
    expect(EnumI18n1.names).to eq(["entry one", "entry two", "entry three"])

    I18n.locale = :ja
    expect(EnumI18n1.name_by_key(:entry1)).to eq("エントリ壱")
    expect(EnumI18n1.name_by_key(:entry2)).to eq("エントリ弐")
    expect(EnumI18n1.name_by_key(:entry3)).to eq("エントリ参")
    expect(EnumI18n1.names).to eq(["エントリ壱", "エントリ弐", "エントリ参"])

    I18n.locale = :en
    expect(EnumI18n1.name_by_key(:entry1)).to eq("entry one")
    expect(EnumI18n1.name_by_key(:entry2)).to eq("entry two")
    expect(EnumI18n1.name_by_key(:entry3)).to eq("entry three")
    expect(EnumI18n1.names).to eq(["entry one", "entry two", "entry three"])
  end

  class EnumBase
    include ::SelectableAttr::Base
  end

  class SelectableAttrMock1 < EnumBase
    selectable_attr :attr1, :default => 2 do
      i18n_scope(:selectable_attrs, :enum1)
      entry 1, :entry1, "エントリ1"
      entry 2, :entry2, "エントリ2"
      entry 3, :entry3, "エントリ3"
    end
  end

  it 'test_attr1_i18n' do
    I18n.locale = :en
    I18n.default_locale = :ja
    I18n.locale = :ja
    expect(I18n.locale).to eq(:ja)
    expect(SelectableAttrMock1.attr1_name_by_key(:entry1)).to eq("エントリ壱")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry2)).to eq("エントリ弐")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry3)).to eq("エントリ参")
    expect(SelectableAttrMock1.attr1_options).to eq([["エントリ壱",1], ["エントリ弐",2], ["エントリ参",3]])

    I18n.locale = :ja
    expect(SelectableAttrMock1.attr1_name_by_key(:entry1)).to eq("エントリ壱")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry2)).to eq("エントリ弐")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry3)).to eq("エントリ参")
    expect(SelectableAttrMock1.attr1_options).to eq([["エントリ壱",1], ["エントリ弐",2], ["エントリ参",3]])

    I18n.locale = :en
    expect(SelectableAttrMock1.attr1_name_by_key(:entry1)).to eq("entry one")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry2)).to eq("entry two")
    expect(SelectableAttrMock1.attr1_name_by_key(:entry3)).to eq("entry three")
    expect(SelectableAttrMock1.attr1_options).to eq([["entry one",1], ["entry two",2], ["entry three",3]])
  end

  class SelectableAttrMock2 < EnumBase
    selectable_attr :enum1, :default => 2 do
      i18n_scope(:selectable_attrs, :enum1)
      entry 1, :entry1, "エントリ1"
      entry 2, :entry2, "エントリ2"
      entry 3, :entry3, "エントリ3"
    end
  end

  it 'test_enum1_i18n' do
    I18n.locale = :ja
    expect(SelectableAttrMock2.enum1_name_by_key(:entry1)).to eq("エントリ壱")
    expect(SelectableAttrMock2.enum1_name_by_key(:entry2)).to eq("エントリ弐")
    expect(SelectableAttrMock2.enum1_name_by_key(:entry3)).to eq("エントリ参")
    expect(SelectableAttrMock2.enum1_options).to eq([["エントリ壱",1], ["エントリ弐",2], ["エントリ参",3]])

    I18n.locale = :en
    expect(SelectableAttrMock2.enum1_name_by_key(:entry1)).to eq("entry one")
    expect(SelectableAttrMock2.enum1_name_by_key(:entry2)).to eq("entry two")
    expect(SelectableAttrMock2.enum1_name_by_key(:entry3)).to eq("entry three")
    expect(SelectableAttrMock2.enum1_options).to eq([["entry one",1], ["entry two",2], ["entry three",3]])
  end

end
