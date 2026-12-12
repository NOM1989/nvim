-- Course JDK/jar paths only exist on the uni server; skip each one that's missing
local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

local jdk25 = "/usr/lib/jvm/java-25-openjdk-amd64"
local jdk21 = "/usr/lib/jvm/java-21-openjdk-amd64"
local jogl = vim.fn.expand "~/jogl26/jogamp-fat.jar"

local config = {
  -- Course code has no build file, so root on nvim's cwd (open nvim inside the
  -- program folder, e.g. ch6_light) so sibling packages like gmaths resolve.
  -- The default would fall back to .git and root at the top of the repo.
  root_dir = function(bufnr, on_dir)
    local build_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "gradlew", "mvnw" }
    on_dir(vim.fs.root(bufnr, build_markers) or vim.fn.getcwd())
  end,
  settings = {
    java = {
      configuration = {},
      project = {
        -- Without this jdtls guesses gmaths/ is its own source root, which
        -- breaks `import gmaths.*`. The root itself holds the default package.
        sourcePaths = { "." },
      },
    },
  },
}

-- jdtls >= 1.63 needs Java 25 to run itself (exits with code 13 on 21)
if exists(jdk25) then
  config.cmd_env = { JAVA_HOME = jdk25 }
end

-- Still compile/check course code against JDK 21
if exists(jdk21) then
  config.settings.java.configuration.runtimes = {
    { name = "JavaSE-21", path = jdk21, default = true },
  }
end

-- Jars for build-file-less projects (VSCode's "Configure Classpath")
if exists(jogl) then
  config.settings.java.project.referencedLibraries = { jogl }
end

return config
