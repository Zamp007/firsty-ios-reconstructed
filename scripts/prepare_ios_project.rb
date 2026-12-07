#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'
require 'xcodeproj'

ROOT = File.expand_path('..', __dir__)
IOS_DIR = File.join(ROOT, 'ios')
RUNNER_DIR = File.join(IOS_DIR, 'Runner')
NATIVE_DIR = File.join(ROOT, 'ios_native')
PBXPROJ_PATH = File.join(IOS_DIR, 'Runner.xcodeproj')

FileUtils.cp(File.join(NATIVE_DIR, 'Podfile'), File.join(IOS_DIR, 'Podfile'))
FileUtils.cp(File.join(NATIVE_DIR, 'Info.plist'), File.join(RUNNER_DIR, 'Info.plist'))
FileUtils.cp(File.join(NATIVE_DIR, 'AppDelegate.swift'), File.join(RUNNER_DIR, 'AppDelegate.swift'))
FileUtils.cp(
  File.join(NATIVE_DIR, 'Runner-Bridging-Header.h'),
  File.join(RUNNER_DIR, 'Runner-Bridging-Header.h')
)

extra_swift = [
  'Esim/EsimConnectPlugin.swift',
  'LiveActivity/FirstyLiveActivityBridge.swift'
]

extra_swift.each do |rel|
  dst = File.join(RUNNER_DIR, rel)
  FileUtils.mkdir_p(File.dirname(dst))
  FileUtils.cp(File.join(NATIVE_DIR, rel), dst)
end

project = Xcodeproj::Project.open(PBXPROJ_PATH)
target = project.targets.find { |t| t.name == 'Runner' }
raise 'Runner target not found!' unless target

runner_group = project.main_group.find_subpath('Runner', true)
runner_group.set_source_tree('<group>')

extra_swift.each do |rel|
  subdir, filename = File.split(rel)
  group = runner_group.find_subpath(subdir, true)
  group.set_source_tree('<group>')
  group.set_path(subdir)
  existing = group.files.find { |f| f.path == filename || f.real_path.to_s.end_with?(rel) }
  file_ref = existing || group.new_file(filename)
  already = target.source_build_phase.files_references.any? { |r| r.real_path.to_s == file_ref.real_path.to_s }
  target.source_build_phase.add_file_reference(file_ref) unless already
end

target.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.firsty.app'
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.6'
  config.build_settings['SWIFT_VERSION'] = '5.0'
  config.build_settings['ENABLE_BITCODE'] = 'NO'
  if config.name == 'Release'
    config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
    config.build_settings['CODE_SIGNING_REQUIRED'] = 'NO'
    config.build_settings['CODE_SIGN_IDENTITY'] = ''
    config.build_settings['EXPANDED_CODE_SIGN_IDENTITY'] = ''
  end
end

project.save

icon_src = File.join(ROOT, 'assets', 'firsty-logo.png')
icon_set_dir = File.join(RUNNER_DIR, 'Assets.xcassets', 'AppIcon.appiconset')
if File.exist?(icon_src) && Dir.exist?(icon_set_dir)
  Dir.glob(File.join(icon_set_dir, '*.png')).each do |png|
    width = `sips -g pixelWidth "#{png}" | awk '/pixelWidth/{print $2}'`.strip
    height = `sips -g pixelHeight "#{png}" | awk '/pixelHeight/{print $2}'`.strip
    next if width.empty? || height.empty?
    system('sips', '-z', height, width, icon_src, '--out', png, out: File::NULL, err: File::NULL)
  end
end

puts '==> Firsty iOS project prepared successfully!'
