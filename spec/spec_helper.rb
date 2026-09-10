require 'rspec/core'
require 'rspec'
require 'rspec/its'
# SelectableAttr::AkmEnum::Entry#name は I18n を前提にしています
require 'i18n'
I18n.config.available_locales = [:en, :ja]

Dir['./spec/support/**/*.rb'].map {|f| require f}

$LOAD_PATH << File.join(File.dirname(__FILE__), '..', 'lib')
require File.join(File.dirname(__FILE__), '..', 'init')
