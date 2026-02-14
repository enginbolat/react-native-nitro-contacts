require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "NitroContacts"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => min_ios_version_supported, :visionos => 1.0 }
  s.source       = { :git => package["repository"]["url"], :tag => "#{s.version}" }

  s.source_files = [
    # Implementation (Swift)
    "ios/**/*.{swift}",
    # Autolinking/Registration (Objective-C++)
    "ios/**/*.{m,mm}",
    # Implementation (C++ objects)
    "cpp/**/*.{hpp,cpp}",
  ]

  load 'nitrogen/generated/ios/NitroContacts+autolinking.rb'
  add_nitrogen_files(s)

  # Expo autolinking discovers transitive native deps (including react-native-nitro-modules).
  # Bare RN CLI only discovers direct dependencies, so NitroModules won't be autolinked.
  # We detect the environment by reading the Podfile content.
  # If we're outside CocoaPods context (e.g., during config command), skip embedding.
  nitro_will_be_autolinked = true
  begin
    podfile = Pod::Config.instance.podfile
    if podfile && podfile.defined_in_file && File.exist?(podfile.defined_in_file.to_s)
      podfile_content = File.read(podfile.defined_in_file)
      nitro_will_be_autolinked = podfile_content.include?('use_expo_modules') ||
                                  podfile_content.include?('NitroModules')
    end
  rescue
    # Outside CocoaPods context (e.g., config command) — keep dependency as-is
    nitro_will_be_autolinked = true
  end

  unless nitro_will_be_autolinked
    Pod::UI.puts "[NitroContacts] NitroModules not autolinked — embedding source files directly."
    nitro_modules_dir = `node -p "require('path').dirname(require.resolve('react-native-nitro-modules/package.json'))"`.strip

    if File.exist?(File.join(nitro_modules_dir, 'NitroModules.podspec'))
      # Remove the pod dependency added by add_nitrogen_files — we'll compile it inline
      s.attributes_hash['dependencies'].delete('NitroModules')

      # Load NitroModules' own helper for version detection
      nitro_utils = File.join(nitro_modules_dir, 'nitro_pod_utils.rb')
      load nitro_utils if File.exist?(nitro_utils)

      # CocoaPods requires relative paths — compute relative path from podspec dir
      require 'pathname'
      nitro_rel = Pathname.new(nitro_modules_dir).relative_path_from(Pathname.new(__dir__)).to_s

      # Include NitroModules source files
      current_source_files = Array(s.attributes_hash['source_files'])
      s.source_files = current_source_files + [
        "#{nitro_rel}/cpp/**/*.{h,hpp,c,cpp}",
        "#{nitro_rel}/ios/**/*.{h,hpp,c,cpp,m,mm,swift}",
      ]

      # Include NitroModules public headers
      current_public_headers = Array(s.attributes_hash['public_header_files'])
      s.public_header_files = current_public_headers + [
        "#{nitro_rel}/cpp/core/*.hpp",
        "#{nitro_rel}/cpp/entrypoint/*.hpp",
        "#{nitro_rel}/cpp/registry/*.hpp",
        "#{nitro_rel}/cpp/jsi/*.hpp",
        "#{nitro_rel}/cpp/platform/*.hpp",
        "#{nitro_rel}/cpp/threading/*.hpp",
        "#{nitro_rel}/cpp/utils/*.hpp",
        "#{nitro_rel}/cpp/views/*.hpp",
        "#{nitro_rel}/ios/core/*.hpp",
        "#{nitro_rel}/ios/utils/*.hpp",
      ]
    end
  end

  # Filter out the Swift-Cxx bridge header from public headers to prevent it from being included in pure ObjC files
  # This is necessary because add_nitrogen_files adds it to public_headers by default
  if s.attributes_hash['public_header_files']
    s.public_header_files = s.attributes_hash['public_header_files'].reject { |h| h.include?("NitroContacts-Swift-Cxx-Bridge.hpp") }
  end

  s.pod_target_xcconfig = {
    "CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES" => "YES",
    "USE_HEADERMAP" => "YES",
    "CLANG_CXX_LANGUAGE_STANDARD" => "c++20",
    "HEADER_SEARCH_PATHS" => [
      "$(PODS_TARGET_SRCROOT)/ios/**",
      "$(PODS_ROOT)/Headers/Private/React-Core",
      "$(PODS_ROOT)/Headers/Public/React-hermes",
      "$(PODS_ROOT)/Headers/Public/hermes-engine"
    ].join(' '),
    "DEFINES_MODULE" => "YES",
    "SWIFT_OBJC_INTEROP_MODE" => "objcxx"
  }

  s.dependency 'React-jsi'
  s.dependency 'React-callinvoker'
  install_modules_dependencies(s)
end
