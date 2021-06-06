# -*- coding: utf-8 -*-
require File.join(File.dirname(__FILE__), 'spec_helper')

describe SelectableAttr::AkmEnum do

  Enum1 = SelectableAttr::AkmEnum.new do
    entry 1, :book, '書籍'
    entry 2, :dvd, 'DVD'
    entry 3, :cd, 'CD'
    entry 4, :vhs, 'VHS'
  end

  it "test_define" do
    expect(Enum1[1].id).to eq(1)
    expect(Enum1[2].id).to eq(2)
    expect(Enum1[3].id).to eq(3)
    expect(Enum1[4].id).to eq(4)
    expect(Enum1[1].key).to eq(:book)
    expect(Enum1[2].key).to eq(:dvd)
    expect(Enum1[3].key).to eq(:cd)
    expect(Enum1[4].key).to eq(:vhs)
    expect(Enum1[1].name).to eq('書籍')
    expect(Enum1[2].name).to eq('DVD')
    expect(Enum1[3].name).to eq('CD')
    expect(Enum1[4].name).to eq('VHS')

    expect(Enum1[:book].id).to eq(1)
    expect(Enum1[:dvd ].id).to eq(2)
    expect(Enum1[:cd  ].id).to eq(3)
    expect(Enum1[:vhs ].id).to eq(4)
    expect(Enum1[:book].key).to eq(:book)
    expect(Enum1[:dvd ].key).to eq(:dvd)
    expect(Enum1[:cd  ].key).to eq(:cd)
    expect(Enum1[:vhs ].key).to eq(:vhs)
    expect(Enum1[:book].name).to eq('書籍')
    expect(Enum1[:dvd].name).to  eq('DVD')
    expect(Enum1[:cd].name).to   eq('CD')
    expect(Enum1[:vhs].name).to  eq('VHS')

    expect(Enum1.values).to eq([['書籍', 1], ['DVD', 2], ['CD', 3], ['VHS', 4]])
    expect(Enum1.values(:name, :id)).to eq([['書籍', 1], ['DVD', 2], ['CD', 3], ['VHS', 4]])
    expect(Enum1.values(:name, :key)).to eq([['書籍', :book], ['DVD', :dvd], ['CD', :cd], ['VHS', :vhs]])
  end

  InetAccess = SelectableAttr::AkmEnum.new do
    entry 1, :email, 'Eメール', :protocol => 'mailto:'
    entry 2, :website, 'ウェブサイト', :protocol => 'http://'
    entry 3, :ftp, 'FTP', :protocol => 'ftp://'
  end

  it "test_define_with_options" do
    expect(InetAccess[1].id).to eq(1)
    expect(InetAccess[2].id).to eq(2)
    expect(InetAccess[3].id).to eq(3)
    expect(InetAccess[1].key).to eq(:email)
    expect(InetAccess[2].key).to eq(:website)
    expect(InetAccess[3].key).to eq(:ftp)


    expect(InetAccess[1].name).to eq('Eメール')
    expect(InetAccess[2].name).to eq('ウェブサイト')
    expect(InetAccess[3].name).to eq('FTP')
    expect(InetAccess[1][:protocol]).to eq('mailto:')
    expect(InetAccess[2][:protocol]).to eq('http://')
    expect(InetAccess[3][:protocol]).to eq('ftp://')

    expect(InetAccess[9].id).to be_nil
    expect(InetAccess[9].key).to be_nil
    expect(InetAccess[9].name).to be_nil
    expect(InetAccess[9][:protocol]).to be_nil
    expect(InetAccess[9][:xxxx]).to be_nil
  end

  it "test_get_by_option" do
    expect(InetAccess[:protocol => 'mailto:']).to eq(InetAccess[1])
    expect(InetAccess[:protocol => 'http://']).to eq(InetAccess[2])
    expect(InetAccess[:protocol => 'ftp://']).to eq(InetAccess[3])
  end

  it "test_null?" do
    expect(InetAccess[1].null?).to eq(false)
    expect(InetAccess[2].null?).to eq(false)
    expect(InetAccess[3].null?).to eq(false)
    expect(InetAccess[9].null?).to eq(true)
    expect(InetAccess[:protocol => 'mailto:'].null?).to eq(false)
    expect(InetAccess[:protocol => 'http://'].null?).to eq(false)
    expect(InetAccess[:protocol => 'ftp://'].null?).to eq(false)
    expect(InetAccess[:protocol => 'svn://'].null?).to eq(true)
  end

  it "test_null_object?" do
    expect(InetAccess[1].null_object?).to eq(false)
    expect(InetAccess[2].null_object?).to eq(false)
    expect(InetAccess[3].null_object?).to eq(false)
    expect(InetAccess[9].null_object?).to eq(true)
    expect(InetAccess[:protocol => 'mailto:'].null_object?).to eq(false)
    expect(InetAccess[:protocol => 'http://'].null_object?).to eq(false)
    expect(InetAccess[:protocol => 'ftp://'].null_object?).to eq(false)
    expect(InetAccess[:protocol => 'svn://'].null_object?).to eq(true)
  end

  it "test_to_hash_array" do
    expect(Enum1.to_hash_array).to eq([
        {:id => 1, :key => :book, :name => '書籍'},
        {:id => 2, :key => :dvd, :name => 'DVD'},
        {:id => 3, :key => :cd, :name => 'CD'},
        {:id => 4, :key => :vhs, :name => 'VHS'}
      ])

    expect(InetAccess.to_hash_array).to eq([
        {:id => 1, :key => :email, :name => 'Eメール', :protocol => 'mailto:'},
        {:id => 2, :key => :website, :name => 'ウェブサイト', :protocol => 'http://'},
        {:id => 3, :key => :ftp, :name => 'FTP', :protocol => 'ftp://'}
      ])
  end

  describe "find" do
    it "with options" do
      expect(InetAccess.find(:protocol => 'http://')).to eq(InetAccess[2])
      expect(InetAccess.find(:protocol => 'svn+ssh://')).to eq(SelectableAttr::AkmEnum::Entry::NULL)
    end

    it "with block" do
      expect(InetAccess.find{|entry| entry.key.to_s =~ /tp/}).to eq(InetAccess[3])
      expect(InetAccess.find{|entry| entry.key.to_s =~ /XXXXXX/}).to eq(SelectableAttr::AkmEnum::Entry::NULL)
    end
  end

  describe :inspect do
    it "NULL" do
      expect(SelectableAttr::AkmEnum::Entry::NULL.inspect).to match(/#<SelectableAttr::AkmEnum::Entry/)
    end

    it "valid" do
      expect(InetAccess[1].inspect).to match(/#<SelectableAttr::AkmEnum::Entry:/)
    end
  end

  describe "SelectableAttr::AkmEnum#name" do
    context "unspecified" do
      subject { SelectableAttr::AkmEnum.new }
      its(:name){ should == nil}
    end

    context "unspecified" do
      subject { r = SelectableAttr::AkmEnum.new; r.name = "foo"; r }
      its(:name){ should == "foo"}
    end

    context "unspecified" do
      subject do
        SelectableAttr::AkmEnum.new do
          name "bar"
        end
      end
      its(:name){ should == "bar"}
    end
  end

  describe "SelectableAttr::AkmEnum::Entry#==" do
    context "same enum entry" do
      subject{ Enum1.entry_by_id(1) } # entry 1, :book, '書籍'
      it{ should == subject}
      it{ should === subject}
      it{ should eql(subject)}
      it{ should equal(subject)}
    end

    context "an enum entry which has same attributes" do
      subject do
        enum = SelectableAttr::AkmEnum.new{ entry(1, :book, '書籍') }
        enum.entry_by_id(1)
      end
      before{ @other = Enum1.entry_by_id(1) }
      it{ should == @other}
      it{ should === @other}
      it{ should_not eql(@other)}
      it{ should_not equal(@other)}
    end

    context "an enum entry which has same id and key" do
      subject do
        enum = SelectableAttr::AkmEnum.new{ entry(1, :book, '料理') }
        enum.entry_by_id(1)
      end
      before{ @other = Enum1.entry_by_id(1) }
      it{ should == @other}
      it{ should === @other}
      it{ should_not eql(@other)}
      it{ should_not equal(@other)}
    end

    context "an enum entry which has same id" do
      subject do
        enum = SelectableAttr::AkmEnum.new{ entry(1, :cook, '料理') }
        enum.entry_by_id(1)
      end
      before{ @other = Enum1.entry_by_id(1) }
      it{ should == @other}
      it{ should_not === @other}
      it{ should_not eql(@other)}
      it{ should_not equal(@other)}
    end
  end

  describe "SelectableAttr::AkmEnum#==" do
    context "same enum object" do
      subject{ Enum1 }
      it{ should == Enum1}
      it{ should === Enum1}
      it{ should eql(Enum1)}
      it{ should equal(Enum1)}
    end

    context "an object which has same entries" do
      subject do
        SelectableAttr::AkmEnum.new do
          entry 1, :book, '書籍'
          entry 2, :dvd, 'DVD'
          entry 3, :cd, 'CD'
          entry 4, :vhs, 'VHS'
        end
      end

      it{ should == Enum1}
      it{ should === Enum1}
      it{ should_not eql(Enum1)}
      it{ should_not equal(Enum1)}
    end

    context "an object which has entries with same id" do
      subject do
        SelectableAttr::AkmEnum.new do
          entry 1, :cook, '料理'
          entry 2, :blueray, 'BD'
          entry 3, :mv, 'Move Directory'
          entry 4, :UHF, 'Ultra High Frequency'
        end
      end

      it{ should == Enum1}
      it{ should_not === Enum1}
      it{ should_not eql(Enum1)}
      it{ should_not equal(Enum1)}
    end

    context "an object which has same entries with different order" do
      subject do
        SelectableAttr::AkmEnum.new do
          entry 1, :book, '書籍'
          entry 3, :cd, 'CD'
          entry 4, :vhs, 'VHS'
          entry 2, :dvd, 'DVD'
        end
      end

      it{ should_not == Enum1}
      it{ should_not === Enum1}
      it{ should_not eql(Enum1)}
      it{ should_not equal(Enum1)}
    end
  end
end
