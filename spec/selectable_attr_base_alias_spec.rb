# -*- coding: utf-8 -*-
require File.join(File.dirname(__FILE__), 'spec_helper')
require 'stringio'

describe SelectableAttr do

  before(:all) do
    I18n.config.available_locales = [:en, :ja]
    @default_locale_backup = I18n.default_locale
    @locale_backup = I18n.locale
  end

  def assert_enum_class_methods(klass, attr = :enum1)
    expect(klass.send("#{attr}_enum").length).to eq(3)
    expected_hash_array = [
        {:id => 1, :key => :entry1, :name => "エントリ1"},
        {:id => 2, :key => :entry2, :name => "エントリ2"},
        {:id => 3, :key => :entry3, :name => "エントリ3"}
      ]
    expect(klass.send("#{attr}_hash_array")).to eq(expected_hash_array)
    expect(klass.send("#{attr}_enum").to_hash_array).to eq(expected_hash_array)
    expect(klass.send("#{attr}_entries").
      map{|entry| {:id => entry.id, :key => entry.key, :name => entry.name} }).
      to eq(expected_hash_array)

    expect(klass.send("#{attr}_ids")).to eq([1,2,3])
    expect(klass.send("#{attr}_ids", :entry2, :entry3)).to eq([2,3])
    expect(klass.send("#{attr}_keys")).to eq([:entry1, :entry2, :entry3])
    expect(klass.send("#{attr}_keys", 1,3)).to eq([:entry1, :entry3])
    expect(klass.send("#{attr}_names")).to eq(["エントリ1", "エントリ2", "エントリ3"])
    expect(klass.send("#{attr}_names", 1,2)).to eq(["エントリ1", "エントリ2"])
    expect(klass.send("#{attr}_names", :entry1, :entry2)).to eq(["エントリ1", "エントリ2"])
    expect(klass.send("#{attr}_options")).to eq([['エントリ1', 1], ['エントリ2', 2], ['エントリ3', 3]])
    expect(klass.send("#{attr}_options", :entry2, :entry3)).to eq([['エントリ2', 2], ['エントリ3', 3]])
    expect(klass.send("#{attr}_options", 1,2)).to eq([['エントリ1', 1], ['エントリ2', 2]])

    expect(klass.send("#{attr}_id_by_key", nil)).to be_nil
    expect(klass.send("#{attr}_id_by_key", :entry1)).to eq(1)
    expect(klass.send("#{attr}_id_by_key", :entry2)).to eq(2)
    expect(klass.send("#{attr}_id_by_key", :entry3)).to eq(3)
    expect(klass.send("#{attr}_name_by_key", nil)).to be_nil
    expect(klass.send("#{attr}_name_by_key", :entry1)).to eq("エントリ1")
    expect(klass.send("#{attr}_name_by_key", :entry2)).to eq("エントリ2")
    expect(klass.send("#{attr}_name_by_key", :entry3)).to eq("エントリ3")

    expect(klass.send("#{attr}_key_by_id", nil)).to be_nil
    expect(klass.send("#{attr}_key_by_id", 1)).to eq(:entry1)
    expect(klass.send("#{attr}_key_by_id", 2)).to eq(:entry2)
    expect(klass.send("#{attr}_key_by_id", 3)).to eq(:entry3)
    expect(klass.send("#{attr}_name_by_id", nil)).to be_nil
    expect(klass.send("#{attr}_name_by_id", 1)).to eq("エントリ1")
    expect(klass.send("#{attr}_name_by_id", 2)).to eq("エントリ2")
    expect(klass.send("#{attr}_name_by_id", 3)).to eq("エントリ3")

    expect(klass.send("#{attr}_id_by_name", nil)).to eq(nil)
    expect(klass.send("#{attr}_id_by_name", "エントリ1")).to eq(1)
    expect(klass.send("#{attr}_id_by_name", "エントリ2")).to eq(2)
    expect(klass.send("#{attr}_id_by_name", "エントリ3")).to eq(3)
    expect(klass.send("#{attr}_key_by_name", nil)).to eq(nil)
    expect(klass.send("#{attr}_key_by_name", "エントリ1")).to eq(:entry1)
    expect(klass.send("#{attr}_key_by_name", "エントリ2")).to eq(:entry2)
    expect(klass.send("#{attr}_key_by_name", "エントリ3")).to eq(:entry3)
  end

  def assert_single_enum_instance_methods(obj, attr = :enum1)
    obj.send("#{attr}=", 1)
    expect(obj.send(attr)).to eq(1)
    expect(obj.enum1_key).to eq(:entry1)
    expect(obj.enum1_name).to eq("エントリ1")
    expect(obj.enum1_entry.to_hash).to eq({:id => 1, :key => :entry1, :name => "エントリ1"})

    obj.enum1_key = :entry2
    expect(obj.send(attr)).to eq(2)
    expect(obj.enum1_key).to eq(:entry2)
    expect(obj.enum1_name).to eq("エントリ2")
    expect(obj.enum1_entry.to_hash).to eq({:id => 2, :key => :entry2, :name => "エントリ2"})

    obj.send("#{attr}=", 3)
    expect(obj.send(attr)).to eq(3)
    expect(obj.enum1_key).to eq(:entry3)
    expect(obj.enum1_name).to eq("エントリ3")
    expect(obj.enum1_entry.to_hash).to eq({:id => 3, :key => :entry3, :name => "エントリ3"})
  end

  class EnumBase
    include ::SelectableAttr::Base
  end

  describe "selectable_attr with default" do
    class EnumMock1 < EnumBase
      selectable_attr :enum1, :default => 2 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    class EnumMock1WithEnum < EnumBase
      selectable_attr :enum1, :default => 2 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "test_selectable_attr1" do
      assert_enum_class_methods(EnumMock1)
      mock1 = EnumMock1.new
      expect(mock1.enum1).to eq(2)
      assert_single_enum_instance_methods(mock1)

      assert_enum_class_methods(EnumMock1WithEnum)
      mock1 = EnumMock1WithEnum.new
      expect(mock1.enum1).to eq(2)
      assert_single_enum_instance_methods(mock1)

      expect(EnumMock1.selectable_attr_type_for(:enum1)).to eq(:single)
      expect(EnumMock1WithEnum.selectable_attr_type_for(:enum1)).to eq(:single)
    end
  end


  describe "attr_enumeable_base" do
    class EnumMock2 < EnumBase
      attr_enumeable_base do |attr|
        attr.to_s.gsub(/(.*)_code(.*)$/){"#{$1}#{$2}"}
      end

      selectable_attr :enum_code1 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    class EnumMock2WithEnum < EnumBase
      attr_enumeable_base do |attr|
        attr.to_s.gsub(/(.*)_code(.*)$/){"#{$1}#{$2}"}
      end

      akm_enum :enum_code1 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "test_selectable_attr2" do
      assert_enum_class_methods(EnumMock2)
      assert_single_enum_instance_methods(EnumMock2.new, :enum_code1)
      assert_enum_class_methods(EnumMock2WithEnum)
      assert_single_enum_instance_methods(EnumMock2WithEnum.new, :enum_code1)
    end
  end


  def assert_multi_enum_instance_methods(obj, patterns)
    expect(obj.enum_array1_hash_array).to eq([
        {:id => 1, :key => :entry1, :name => "エントリ1", :select => false},
        {:id => 2, :key => :entry2, :name => "エントリ2", :select => false},
        {:id => 3, :key => :entry3, :name => "エントリ3", :select => false}
      ])
    expect(obj.enum_array1_selection).to eq([false, false, false])
    expect(obj.enum_array1).to be_nil
    expect(obj.enum_array1_entries).to eq([])
    expect(obj.enum_array1_keys).to eq([])
    expect(obj.enum_array1_names).to eq([])

    obj.enum_array1 = patterns[0]
    expect(obj.enum_array1).to eq(patterns[0])
    expect(obj.enum_array1_hash_array).to eq([
        {:id => 1, :key => :entry1, :name => "エントリ1", :select => false},
        {:id => 2, :key => :entry2, :name => "エントリ2", :select => false},
        {:id => 3, :key => :entry3, :name => "エントリ3", :select => false}
      ])
    expect(obj.enum_array1_selection).to eq([false, false, false])
    expect(obj.enum_array1_entries).to eq([])
    expect(obj.enum_array1_keys).to eq([])
    expect(obj.enum_array1_names).to eq([])

    obj.enum_array1 = patterns[1]
    expect(obj.enum_array1).to eq(patterns[1])
    expect(obj.enum_array1_hash_array).to eq([
        {:id => 1, :key => :entry1, :name => "エントリ1", :select => false},
        {:id => 2, :key => :entry2, :name => "エントリ2", :select => false},
        {:id => 3, :key => :entry3, :name => "エントリ3", :select => true}
      ])
    expect(obj.enum_array1_selection).to eq([false, false, true])
    expect(obj.enum_array1_entries.map(&:id)).to eq([3])
    expect(obj.enum_array1_keys).to eq([:entry3])
    expect(obj.enum_array1_names).to eq(['エントリ3'])

    obj.enum_array1 = patterns[3]
    expect(obj.enum_array1).to eq(patterns[3])
    expect(obj.enum_array1_hash_array).to eq([
        {:id => 1, :key => :entry1, :name => "エントリ1", :select => false},
        {:id => 2, :key => :entry2, :name => "エントリ2", :select => true},
        {:id => 3, :key => :entry3, :name => "エントリ3", :select => true}
      ])
    expect(obj.enum_array1_selection).to eq([false, true, true])
    expect(obj.enum_array1_entries.map(&:id)).to eq([2, 3])
    expect(obj.enum_array1_keys).to eq([:entry2, :entry3])
    expect(obj.enum_array1_names).to eq(['エントリ2', 'エントリ3'])

    obj.enum_array1 = patterns[7]
    expect(obj.enum_array1).to eq(patterns[7])
    expect(obj.enum_array1_hash_array).to eq([
        {:id => 1, :key => :entry1, :name => "エントリ1", :select => true},
        {:id => 2, :key => :entry2, :name => "エントリ2", :select => true},
        {:id => 3, :key => :entry3, :name => "エントリ3", :select => true}
      ])
    expect(obj.enum_array1_selection).to eq([true, true, true])
    expect(obj.enum_array1_ids).to eq([1, 2, 3])
    expect(obj.enum_array1_entries.map(&:id)).to eq([1, 2, 3])
    expect(obj.enum_array1_keys).to eq([:entry1, :entry2, :entry3])
    expect(obj.enum_array1_names).to eq(['エントリ1', 'エントリ2', 'エントリ3'])

    obj.enum_array1_ids = [1,3]; expect(obj.enum_array1).to eq(patterns[5])
    obj.enum_array1_ids = [1,2]; expect(obj.enum_array1).to eq(patterns[6])
    obj.enum_array1_ids = [2]; expect(obj.enum_array1).to eq(patterns[2])

    obj.enum_array1_keys = [:entry1,:entry3]; expect(obj.enum_array1).to eq(patterns[5])
    obj.enum_array1_keys = [:entry1,:entry2]; expect(obj.enum_array1).to eq(patterns[6])
    obj.enum_array1_keys = [:entry2]; expect(obj.enum_array1).to eq(patterns[2])

    obj.enum_array1_selection = [true, false, true]; expect(obj.enum_array1).to eq(patterns[5])
    obj.enum_array1_selection = [true, true, false]; expect(obj.enum_array1).to eq(patterns[6])
    obj.enum_array1_selection = [false, true, false]; expect(obj.enum_array1).to eq(patterns[2])

    obj.enum_array1_ids = "1,3"; expect(obj.enum_array1).to eq(patterns[5])
    obj.enum_array1_ids = "1,2"; expect(obj.enum_array1).to eq(patterns[6])
    obj.enum_array1_ids = "2"; expect(obj.enum_array1).to eq(patterns[2])
  end

  describe ":convert_with => :binary_string" do
    class EnumMock3 < EnumBase
      multi_selectable_attr :enum_array1, :convert_with => :binary_string do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    class EnumMock3WithEnumArray < EnumBase
      enum_array :enum_array1, :convert_with => :binary_string do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "test_multi_selectable_attr_with_binary_string" do
      expected = (0..7).map{|i| '%03b' % i} # ["000", "001", "010", "011", "100", "101", "110", "111"]
      assert_enum_class_methods(EnumMock3, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock3.new, expected)
      assert_enum_class_methods(EnumMock3WithEnumArray, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock3WithEnumArray.new, expected)
      expect(EnumMock3.selectable_attr_type_for(:enum_array1)).to eq(:multi)
    end
  end

  describe "multi_selectable_attr" do
    class EnumMock4 < EnumBase
      multi_selectable_attr :enum_array1 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    class EnumMock4WithEnumArray < EnumBase
      enum_array :enum_array1 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "test_multi_selectable_attr2" do
      # [[], [3], [2], [2, 3], [1], [1, 3], [1, 2], [1, 2, 3]]
      expected =
        (0..7).map do |i|
          s = '%03b' % i
          a = s.split('').map{|v| v.to_i}
          ret = []
          a.each_with_index{|val, pos| ret << pos + 1 if val == 1}
          ret
        end
      assert_enum_class_methods(EnumMock4, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock4.new, expected)
      assert_enum_class_methods(EnumMock4WithEnumArray, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock4WithEnumArray.new, expected)
    end
  end

  describe "convert_with" do
    class EnumMock5 < EnumBase
      multi_selectable_attr :enum_array1, :convert_with => :comma_string do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    class EnumMock5WithEnumArray < EnumBase
      enum_array :enum_array1, :convert_with => :comma_string do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "test_multi_selectable_attr_with_comma_string" do
      # ["", "3", "2", "2,3", "1", "1,3", "1,2", "1,2,3"]
      expected =
        (0..7).map do |i|
          s = '%03b' % i
          a = s.split('').map{|v| v.to_i}
          ret = []
          a.each_with_index{|val, pos| ret << pos + 1 if val == 1}
          ret.join(',')
        end
      assert_enum_class_methods(EnumMock5, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock5.new, expected)
      assert_enum_class_methods(EnumMock5WithEnumArray, :enum_array1)
      assert_multi_enum_instance_methods(EnumMock5WithEnumArray.new, expected)
    end
  end

  describe "selectable_attr_name_pattern" do
    class EnumMock6 < EnumBase
      # self.selectable_attr_name_pattern = /(_cd$|_code$|_cds$|_codes$)/
      selectable_attr :category_id do
        entry "01", :category1, "カテゴリ1"
        entry "02", :category2, "カテゴリ2"
      end
    end

    class EnumMock7 < EnumBase
      self.selectable_attr_name_pattern = /(_cd$|_id$|_cds$|_ids$)/
      selectable_attr :category_id do
        entry "01", :category1, "カテゴリ1"
        entry "02", :category2, "カテゴリ2"
      end
    end

    it "test_selectable_attr_name_pattern" do
      expect(EnumMock6.selectable_attr_name_pattern).to eq(/(_cd$|_code$|_cds$|_codes$)/)
      expect(EnumMock6.respond_to?(:category_enum)).to eq(false)
      expect(EnumMock6.respond_to?(:category_id_enum)).to eq(true)
      expect(EnumMock6.new.respond_to?(:category_key)).to eq(false)
      expect(EnumMock6.new.respond_to?(:category_id_key)).to eq(true)

      expect(EnumMock7.selectable_attr_name_pattern).to eq(/(_cd$|_id$|_cds$|_ids$)/)
      expect(EnumMock7.respond_to?(:category_enum)).to eq(true)
      expect(EnumMock7.respond_to?(:category_id_enum)).to eq(false)
      expect(EnumMock7.new.respond_to?(:category_key)).to eq(true)
      expect(EnumMock7.new.respond_to?(:category_id_key)).to eq(false)
    end
  end

  describe "has_attr" do
    class ConnectableMock1 < EnumBase
      class << self
        def columns; end
        def connection; end
        def connectec?; end
        def table_exists?; end
      end
    end

    it "should return false if column does exist" do
      expect(ConnectableMock1).to receive(:connected?).and_return(true)
      expect(ConnectableMock1).to receive(:table_exists?).and_return(true)
      expect(ConnectableMock1).to receive(:columns).and_return([double(:column1, :name => :column1)])
      expect(ConnectableMock1.has_attr(:column1)).to eq(true)
    end

    it "should return false if column doesn't exist" do
      expect(ConnectableMock1).to receive(:connected?).and_return(true)
      expect(ConnectableMock1).to receive(:table_exists?).and_return(true)
      expect(ConnectableMock1).to receive(:columns).and_return([double(:column1, :name => :column1)])
      expect(ConnectableMock1.has_attr(:unknown_column)).to eq(false)
    end

    it "should return nil unless connected" do
      expect(ConnectableMock1).to receive(:connected?).and_return(false)
      expect(ConnectableMock1).to receive(:table_exists?).and_return(false)
      expect(ConnectableMock1.has_attr(:unknown_column)).to eq(false)
    end

    it "should return nil if can't connection cause of Exception" do
      expect(ConnectableMock1).to receive(:connected?).twice.and_return(false)
      expect(ConnectableMock1).to receive(:connection).and_raise(IOError.new("can't connect to DB"))
      expect(ConnectableMock1.has_attr(:unknown_column)).to eq(nil)
    end
  end

  describe "enum_for" do
    class EnumMock10 < EnumBase
      selectable_attr :enum1, :default => 2 do
        entry 1, :entry1, "エントリ1"
        entry 2, :entry2, "エントリ2"
        entry 3, :entry3, "エントリ3"
      end
    end

    it "return constant by Symbol access" do
      enum1 = EnumMock10.enum_for(:enum1)
      expect(enum1.class).to eq(SelectableAttr::AkmEnum)
    end

    it "return constant by String access" do
      enum1 = EnumMock10.enum_for('enum1')
      expect(enum1.class).to eq(SelectableAttr::AkmEnum)
    end

    it "return nil for unexist attr" do
      enum1 = EnumMock10.enum_for('unexist_attr')
      expect(enum1).to eq(nil)
    end

  end

  describe "define_accessor" do
    class DefiningMock1 < EnumBase
      class << self
        def attr_accessor_with_default(*args); end
      end
    end

    it "should call attr_accessor_with_default when both of attr_accessor and default are given" do
      expect(DefiningMock1).to receive(:attr_accessor_with_default).with(:enum1, 1)
      DefiningMock1.define_accessor(:attr => :enum1, :attr_accessor => true, :default => 1)
    end

    it "should call attr_accessor_with_default when default are given but attr_accessor is not TRUE" do
      expect(SelectableAttr.logger).to receive(:warn).with(":default option ignored for enum1")
      DefiningMock1.define_accessor(:attr => :enum1, :attr_accessor => false, :default => 1)
    end

    it "warning message to logger" do
      io = StringIO.new
      SelectableAttr.logger = Logger.new(io)
      DefiningMock1.define_accessor(:attr => :enum1, :attr_accessor => false, :default => 1)
      io.rewind
      expect(io.read).to match(/WARN -- : :default option ignored for enum1$/)
    end


  end


end
