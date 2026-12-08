#!/usr/bin/env ruby
# frozen_string_literal: true

require 'optparse'
require_relative 'ls_command'

options = {}
OptionParser.new do |opt|
  opt.on('-a') { options[:all] = true }
  opt.on('-r') { options[:reverse] = true }
  opt.on('-l') { options[:long] = true }
end.parse(ARGV)

puts LsCommand.new(**options).run
