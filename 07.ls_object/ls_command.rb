# frozen_string_literal: true

require_relative 'file_entry'
require_relative 'short_formatter'
require_relative 'long_formatter'

class LsCommand
  def initialize(all: false, reverse: false, long: false)
    @all = all
    @reverse = reverse
    @long = long
  end

  def run
    entries = file_names.map { |name| FileEntry.new(name) }
    formatter = @long ? LongFormatter.new(entries) : ShortFormatter.new(entries)
    formatter.output
  end

  private

  def file_names
    names = Dir.glob('*', @all ? File::FNM_DOTMATCH : 0)
    @reverse ? names.reverse : names
  end
end
