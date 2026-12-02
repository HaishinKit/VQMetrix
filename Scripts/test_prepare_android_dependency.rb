#!/usr/bin/env ruby
require 'fileutils'
require 'json'
require 'minitest/autorun'
require 'open3'
require 'tmpdir'

class PrepareAndroidDependencyTest < Minitest::Test
  def setup
    @directory = Dir.mktmpdir('vqmetrix-adapter-test-')
    @root = File.join(@directory, 'VQMetrix')
    @sdk = File.join(@directory, 'HaishinKit.kt')
    FileUtils.mkdir_p([File.join(@root, 'Scripts'), File.join(@root, 'Support'), @sdk])
    FileUtils.cp(File.join(__dir__, 'prepare_dependencies.rb'), File.join(@root, 'Scripts'))
    @marker = File.join(@sdk, 'app/vqmetrix/src/main/java/com/haishinkit/app/vqmetrix/MixerCapture.kt')
    FileUtils.mkdir_p(File.dirname(@marker))
    File.write(@marker, '// Released capture module fixture')
    File.write(File.join(@sdk, 'app/vqmetrix/build.gradle.kts'), 'implementation("com.github.HaishinKit:VQMetrix:$transferVersion")')
    git('init', '-q')
    git('add', '.')
    git('-c', 'user.name=AdapterTests', '-c', 'user.email=tests@example.invalid', 'commit', '-qm', 'Pinned release fixture')
    revision = git('rev-parse', 'HEAD').strip
    File.write(File.join(@root, 'Support/dependencies.json'), JSON.generate('android' => { 'repository' => 'HaishinKit/HaishinKit.kt', 'revision' => revision, 'version' => '0.21.2' }))
  end

  def teardown
    FileUtils.remove_entry(@directory)
  end

  def test_released_module_is_verified_without_modifying_checkout
    output, status = prepare
    assert status.success?, output
    assert_includes output, 'no development patch is required'
    assert_empty git('status', '--porcelain')
  end

  def test_wrong_revision_is_rejected_even_when_capture_module_exists
    git('-c', 'user.name=AdapterTests', '-c', 'user.email=tests@example.invalid', 'commit', '--allow-empty', '-qm', 'Different revision')
    output, status = prepare
    refute status.success?
    assert_includes output, 'Wrong HaishinKit.kt revision'
    assert_empty git('status', '--porcelain')
  end

  def test_missing_module_does_not_apply_legacy_patch
    FileUtils.rm(@marker)
    before = git('status', '--porcelain')
    output, status = prepare
    refute status.success?
    assert_includes output, 'legacy Android patch must not be applied'
    assert_equal before, git('status', '--porcelain')
  end

  private

  def git(*arguments)
    output, status = Open3.capture2e('git', *arguments, chdir: @sdk)
    raise output unless status.success?
    output
  end

  def prepare
    Open3.capture2e(RbConfig.ruby, File.join(@root, 'Scripts/prepare_dependencies.rb'), 'android')
  end
end
