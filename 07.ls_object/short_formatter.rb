# frozen_string_literal: true

require 'io/console'

class ShortFormatter
  MAX_COLUMNS = 3

  def initialize(entries)
    @entries = entries
  end

  def output
    names = @entries.map(&:name)
    name_width = names.map(&:length).max
    rows(names, column_count(name_width)).map do |row|
      row.map { |name| name.ljust(name_width) }.join(' ')
    end.join("\n")
  end

  private

  def column_count(name_width)
    (terminal_width / (name_width + 1)).floor.clamp(1, MAX_COLUMNS)
  end

  def terminal_width
    IO.console.winsize[1]
  end

  def rows(names, columns)
    row_count = names.size.ceildiv(columns)
    names.each_slice(row_count)
         .map { |column| column.fill('', column.size...row_count) }
         .transpose
  end
end
