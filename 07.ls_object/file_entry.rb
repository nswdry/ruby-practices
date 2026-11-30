# frozen_string_literal: true

require 'etc'

class FileEntry
  TYPE_CHARS = {
    'file' => '-',
    'directory' => 'd',
    'characterSpecial' => 'c',
    'blockSpecial' => 'b',
    'fifo' => 'p',
    'link' => 'l',
    'socket' => 's'
  }.freeze

  PERMISSION_BITS = [
    { r: 0o400, w: 0o200, x: 0o100, special: 0o4000, exec: %w[s S] },
    { r: 0o040, w: 0o020, x: 0o010, special: 0o2000, exec: %w[s S] },
    { r: 0o004, w: 0o002, x: 0o001, special: 0o1000, exec: %w[t T] }
  ].freeze

  attr_reader :name

  def initialize(name)
    @name = name
    @stat = File.lstat(name)
  end

  def type
    TYPE_CHARS.fetch(@stat.ftype, '?')
  end

  def permission
    PERMISSION_BITS.map { |bits| rwx_chars(bits) }.join
  end

  def nlink
    @stat.nlink
  end

  def owner
    Etc.getpwuid(@stat.uid).name
  end

  def group
    Etc.getgrgid(@stat.gid).name
  end

  def size
    @stat.size
  end

  def blocks
    @stat.blocks
  end

  def mtime
    @stat.mtime
  end

  private

  def rwx_chars(bits)
    r = @stat.mode.anybits?(bits[:r]) ? 'r' : '-'
    w = @stat.mode.anybits?(bits[:w]) ? 'w' : '-'
    "#{r}#{w}#{x_char(bits)}"
  end

  def x_char(bits)
    executable = @stat.mode.anybits?(bits[:x])
    if @stat.mode.anybits?(bits[:special])
      executable ? bits[:exec][0] : bits[:exec][1]
    else
      executable ? 'x' : '-'
    end
  end
end
