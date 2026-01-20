def _gensh_rule_impl(ctx):
    main_sh = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(main_sh, "", is_executable = False)
    lib_sh = ctx.actions.declare_file(ctx.label.name + "_lib.sh")
    ctx.actions.write(lib_sh, "", is_executable = False)
    return DefaultInfo(files = depset([main_sh, lib_sh]))

gensh_rule = rule(
    implementation = _gensh_rule_impl,
    attrs = {
        # Demonstrate a workaround by explicitly declaring outputs
        "outs": attr.output_list(),
    }
)

def _local_sh_test_impl(ctx):
    data = []
    for d in [ctx.file.src] + ctx.files.data:
        if d.is_source:
            dst = ctx.actions.declare_file(d.basename, sibling = d)
            ctx.actions.run_shell(
                inputs = [d],
                outputs = [dst],
                command = "cp {} {}".format(d.path, dst.path),
            )
            data.append(dst)
        else:
            data.append(d)

    script = ctx.actions.declare_file(ctx.label.name)
    script_content = """#!/bin/sh
set -eu
sh_path="$RUNFILES_DIR/{workspace}/{short_path}"
cat $sh_path
""".format(
        workspace = ctx.workspace_name,
        short_path = ctx.file.src.short_path,
    )
    ctx.actions.write(script, script_content, is_executable = True)
    return DefaultInfo(
        executable = script,
        runfiles = ctx.runfiles(files = data),
    )

local_sh_test = rule(
    implementation = _local_sh_test_impl,
    attrs = {
        "src": attr.label(allow_single_file = True),
        "data": attr.label_list(allow_files = True),
    },
    test = True,
)
