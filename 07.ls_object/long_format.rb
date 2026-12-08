# frozen_string_literal: true

require 'date'

class LongFormat
  RECENT_MONTHS = 6

  def initialize(entries)
    @entries = entries
  end

  def output
    widths = column_widths
    lines = @entries.map { |entry| format_line(entry, widths) }
    ["total #{@entries.sum(&:blocks)}", lines].flatten
  end

  private

  def column_widths
    {
      nlink: max_width(&:nlink),
      owner: max_width(&:owner),
      group: max_width(&:group),
      size: max_width(&:size)
    }
  end

  def max_width(&)
    @entries.map(&).map { |value| value.to_s.length }.max
  end

  def format_line(entry, widths)
    format "%s%s  %-#{widths[:nlink]}d %#{widths[:owner]}s  %#{widths[:group]}s  %#{widths[:size]}d %s %s",
           entry.type, entry.permission, entry.nlink, entry.owner, entry.group, entry.size,
           format_mtime(entry.mtime), entry.name
  end

  def format_mtime(mtime)
    recent = mtime.to_date >= Date.today << RECENT_MONTHS
    mtime.strftime(recent ? '%b %_d %H:%M' : '%b %_d %Y')
  end
end
