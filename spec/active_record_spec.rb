# -*- coding: utf-8 -*-
require File.join(File.dirname(__FILE__), 'spec_helper')
require 'tmpdir'
require 'active_record'
require 'sqlite3'

describe 'ActiveRecord との組み合わせ' do
  ENTRIES_FOR_ACTIVE_RECORD = Proc.new do
    entry '01', :book, '書籍'
    entry '02', :dvd,  'DVD'
    entry '03', :cd,   'CD'
  end

  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      @database = File.join(dir, 'test.sqlite3')
      db = SQLite3::Database.new(@database)
      db.execute(<<-SQL)
        CREATE TABLE products (
          id INTEGER PRIMARY KEY, kind_cd VARCHAR, tags VARCHAR, flags VARCHAR
        )
      SQL
      db.close
      connect_to(@database)
      begin
        example.run
      ensure
        ActiveRecord::Base.remove_connection
      end
    end
  end

  # establish_connection した時点では、まだ DB には接続されていません
  def connect_to(database)
    ActiveRecord::Base.establish_connection(:adapter => 'sqlite3', :database => database)
  end

  def define_product
    Class.new(ActiveRecord::Base) do
      self.table_name = 'products'
      def self.name; 'Product'; end
      include ::SelectableAttr::Base

      selectable_attr(:kind_cd, &ENTRIES_FOR_ACTIVE_RECORD)
      multi_selectable_attr(:tags, :convert_with => :comma_string, &ENTRIES_FOR_ACTIVE_RECORD)
      multi_selectable_attr(:flags, :convert_with => :binary_string, &ENTRIES_FOR_ACTIVE_RECORD)
      yield(self) if block_given?
    end
  end

  def stored_values(column)
    ActiveRecord::Base.connection_pool.with_connection do |connection|
      connection.select_values("SELECT #{column} FROM products")
    end
  end

  it 'selectable_attr の値を保存できます' do
    klass = define_product
    product = klass.new(:kind_key => :dvd)
    product.save!
    expect(stored_values(:kind_cd)).to eq(['02'])
    expect(klass.find(product.id).kind_name).to eq('DVD')
  end

  it 'xxx_key= による変更が検知されます' do
    product = define_product.create!(:kind_cd => '01')
    product.kind_key = :cd
    expect(product.changes).to eq('kind_cd' => ['01', '03'])
  end

  it 'multi_selectable_attr の値を保存できます' do
    klass = define_product
    product = klass.new(:tags_ids => ['01', '03'], :flags_keys => [:book, :cd])
    product.save!
    expect(stored_values(:tags)).to eq(['01,03'])
    expect(stored_values(:flags)).to eq(['101'])
    expect(klass.find(product.id).tags_keys).to eq([:book, :cd])
  end

  it 'カラムのない属性にはアクセサが定義されます' do
    klass = define_product do |k|
      k.selectable_attr(:virtual_cd, :default => '01', &ENTRIES_FOR_ACTIVE_RECORD)
    end
    expect(klass.new.virtual_key).to eq(:book)
  end

  it 'has_attr でカラムの有無が分かります' do
    klass = define_product
    expect(klass.has_attr(:kind_cd)).to eq(true)
    expect(klass.has_attr(:unknown_cd)).to eq(false)
  end

  describe 'ActiveRecord::Base.connection の使用が禁止されている場合' do
    around do |example|
      unless ActiveRecord.respond_to?(:permanent_connection_checkout=)
        skip 'Rails 7.2 以降の設定です'
      end
      original = ActiveRecord.permanent_connection_checkout
      ActiveRecord.permanent_connection_checkout = :disallowed
      begin
        example.run
      ensure
        ActiveRecord.permanent_connection_checkout = original
      end
    end

    it '未接続の状態で定義しても値を保存できます' do
      expect(ActiveRecord::Base.connected?).to be_falsey
      define_product.new(:kind_cd => '02').save!
      expect(stored_values(:kind_cd)).to eq(['02'])
    end
  end

  describe 'クラスの定義時に DB に接続できない場合' do
    # ディレクトリは DB として開けないので、必ず接続に失敗します
    before { connect_to(@dir) }

    it '例外にならず has_attr は nil を返します' do
      klass = nil
      expect { klass = define_product }.not_to raise_error
      expect(klass.has_attr(:unknown_cd)).to eq(nil)
      expect(klass.kind_options).to eq([['書籍', '01'], ['DVD', '02'], ['CD', '03']])
    end

    it '接続できるようになれば値を保存できます' do
      klass = define_product
      connect_to(@database)
      klass.new(:kind_cd => '02').save!
      expect(stored_values(:kind_cd)).to eq(['02'])
    end
  end
end
