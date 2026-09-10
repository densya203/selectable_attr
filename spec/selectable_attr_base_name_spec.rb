# -*- coding: utf-8 -*-
require File.join(File.dirname(__FILE__), 'spec_helper')

describe 'base_name の解決' do

  describe '既定の名前付け規則' do
    class DefaultNamed
      include ::SelectableAttr::Base
      selectable_attr :product_type_cd do
        entry '01', :book, '書籍'
        entry '02', :dvd,  'DVD'
      end
    end

    it '_cd を落とした名前が base_name になります' do
      expect(DefaultNamed.enum_base_name('product_type_cd')).to eq('product_type')
    end

    it 'enum_for で enum を引けます' do
      expect(DefaultNamed.enum_for('product_type_cd')).to eq(DefaultNamed.product_type_enum)
    end
  end

  describe ':base_name オプション' do
    class BaseNameOption
      include ::SelectableAttr::Base
      selectable_attr :product_type_cd, :base_name => 'type' do
        entry '01', :book, '書籍'
        entry '02', :dvd,  'DVD'
      end
    end

    it '指定した名前でメソッドが定義されます' do
      expect(BaseNameOption.type_options).to eq([['書籍', '01'], ['DVD', '02']])
    end

    it 'enum_base_name が指定した名前を返します' do
      expect(BaseNameOption.enum_base_name('product_type_cd')).to eq('type')
    end

    it 'enum_for で enum を引けます' do
      expect(BaseNameOption.enum_for('product_type_cd')).to eq(BaseNameOption.type_enum)
    end

    it 'シンボルで問い合わせても引けます' do
      expect(BaseNameOption.enum_base_name(:product_type_cd)).to eq('type')
    end
  end

  describe 'selectable_attr_name_pattern' do
    class PatternNamed
      include ::SelectableAttr::Base
      self.selectable_attr_name_pattern = /^product_|_cd$/
      selectable_attr :product_type_cd do
        entry '01', :book, '書籍'
      end
    end

    it 'パターンを適用した名前になります' do
      expect(PatternNamed.enum_base_name('product_type_cd')).to eq('type')
      expect(PatternNamed.type_options).to eq([['書籍', '01']])
    end

    it 'enum_for で enum を引けます' do
      expect(PatternNamed.enum_for('product_type_cd')).to eq(PatternNamed.type_enum)
    end
  end

  describe 'attr_enumeable_base' do
    class ProcessorNamed
      include ::SelectableAttr::Base
      attr_enumeable_base {|attr| attr.to_s.sub(/_cd$/, '') + '_kind' }
      selectable_attr :product_type_cd do
        entry '01', :book, '書籍'
      end
    end

    it 'ブロックの結果が base_name になります' do
      expect(ProcessorNamed.enum_base_name('product_type_cd')).to eq('product_type_kind')
      expect(ProcessorNamed.product_type_kind_options).to eq([['書籍', '01']])
    end
  end

  describe '継承' do
    class ParentNamed
      include ::SelectableAttr::Base
      selectable_attr :product_type_cd, :base_name => 'type' do
        entry '01', :book, '書籍'
      end
    end
    class ChildNamed < ParentNamed; end

    it 'サブクラスからも base_name を引けます' do
      expect(ChildNamed.enum_base_name('product_type_cd')).to eq('type')
    end

    it 'サブクラスからも enum_for で引けます' do
      expect(ChildNamed.enum_for('product_type_cd')).to eq(ParentNamed.type_enum)
    end
  end

  describe '複数の属性をまとめて定義した場合' do
    class MultiAttrNamed
      include ::SelectableAttr::Base
      selectable_attr :foo_cd, :bar_cd do
        entry '01', :book, '書籍'
      end
    end

    it 'それぞれの属性の base_name を引けます' do
      expect(MultiAttrNamed.enum_base_name('foo_cd')).to eq('foo')
      expect(MultiAttrNamed.enum_base_name('bar_cd')).to eq('bar')
    end
  end

  describe '未定義の属性' do
    it '既定の規則で名前を組み立てます' do
      expect(DefaultNamed.enum_base_name('unknown_cd')).to eq('unknown')
    end

    it 'enum_for は nil を返します' do
      expect(DefaultNamed.enum_for('unknown_cd')).to be_nil
    end
  end

  describe 'multi_selectable_attr' do
    class MultiBaseNameOption
      include ::SelectableAttr::Base
      multi_selectable_attr :room_type_cd, :base_name => 'room' do
        entry '01', :single, 'シングル'
      end
    end

    it 'enum_base_name が指定した名前を返します' do
      expect(MultiBaseNameOption.enum_base_name('room_type_cd')).to eq('room')
    end
  end
end
