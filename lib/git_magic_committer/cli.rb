# lib/git_magic_committer/cli.rb
# frozen_string_literal: true

require "thor"
require "open3"

module GitMagicCommitter
  class CLI < Thor
    desc "commit", "Adiciona mudanças, cria commit e (opcional) dá push."
    method_option :message, aliases: "-m", type: :string, required: true
    method_option :all,     aliases: "-a", type: :boolean, default: true
    method_option :push,                  type: :boolean, default: true
    method_option :remote,               type: :string,  default: "origin"
    method_option :branch,               type: :string,  default: nil

    def commit
      ensure_git_repo!
      run!("git fetch --all --prune")
      run!("git add -A") if options[:all]

      if clean_working_tree?
        say "Nada para commitar.", :yellow
        exit 0
      end

      msg = options[:message].strip
      run!(%{git commit -m "#{msg.gsub('"','\\"')}"})

      if options[:push]
        branch = options[:branch] || current_branch
        run!(%{git push #{options[:remote]} #{branch}})
        say "✅ Pronto!", :green
      end
    end

    no_commands do
      def ensure_git_repo!; run!("git rev-parse --is-inside-work-tree"); end
      def current_branch;  run!("git rev-parse --abbrev-ref HEAD", capture: true).strip; end
      def clean_working_tree?; run!("git status --porcelain", capture: true).strip.empty?; end
      def run!(cmd, capture: false)
        if capture
          out, st = Open3.capture2e(cmd)
          raise out unless st.success?
          out
        else
          system(cmd) || raise("Comando falhou: #{cmd}")
        end
      end
    end
  end
end